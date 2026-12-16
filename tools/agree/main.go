// Command agree checks the sweep predictor against the Gno VM.
//
// The VM is the only judge of what a cut deletes. A filetest can not ask it,
// but it can show it: with a "Realm:" directive a filetest prints the store log
// of every realm call, which lists each object created (c), updated (u) and
// deleted (d) with its object ID, and prints the JSON of every created object.
//
// For each rigging this program writes a filetest that, for every rope, hangs
// a fresh rig, cuts that one rope, and prints the predictor's answer as an
// "AGREE" line. It runs the filetests with -update-golden-tests so the real
// store log is written into each file, then reads the log back:
//
//   - the log of the hang names every object: the JSON of a thing's struct has
//     its name, the box that holds it and the array of ropes it owns;
//   - the log of the cut lists the deleted object IDs;
//   - the deleted IDs are mapped to thing names through the hang's JSON, and
//     that set must equal the names the predictor printed.
//
// It also fails if the cut deleted an object that belongs to no thing, or only
// part of a thing's objects. Build it with `go build -o agree ./tools/agree` from inside tools/agree, then run it from the repository root.
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

var (
	seeds    = flag.Int("seeds", 200, "number of random riggings, with ghost pairs and hidden holds, built by the test realm")
	days     = flag.Int("days", 14, "number of nightly riggings run through the real realm, one per day")
	keep     = flag.Bool("keep", false, "keep the generated filetests")
	gnoBin   = flag.String("gno", "gno", "gno command")
	workDir  = flag.String("dir", ".agree", "directory for the generated filetests, inside the repository")
	baseDay  = flag.Int64("day", 20800, "first day number for the nightly riggings")
	realmMax = 6
)

type trial struct {
	file   string
	rig    string
	rope   int
	expect string // names the predictor printed, comma separated
	names  []string
	hooks  []int
	ropes  [][3]int // from, slot, to
}

func main() {
	flag.Parse()
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, "FAIL:", err)
		os.Exit(1)
	}
}

func run() error {
	dir := *workDir
	_ = os.RemoveAll(dir)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	if !*keep {
		defer os.RemoveAll(dir)
	}
	mustWrite(filepath.Join(dir, "gnomod.toml"), "module = \"gno.land/r/cutloose/agreetmp\"\ngno = \"0.9\"\n")
	var files []string
	for l := 1; l <= realmMax; l++ {
		files = append(files, writeRealm(dir, l, 0))
	}
	for d := 0; d < *days; d++ {
		files = append(files, writeRealm(dir, 7, *baseDay+int64(d)))
	}
	for s := 0; s < *seeds; s++ {
		files = append(files, writeFixture(dir, int64(s)))
	}
	cmd := exec.Command(*gnoBin, "test", "-update-golden-tests", "./"+dir)
	out, err := cmd.CombinedOutput()
	if err != nil {
		return fmt.Errorf("gno test: %v\n%s", err, tail(string(out), 4000))
	}

	var (
		rigs, rigsOK     = map[string]bool{}, map[string]bool{}
		cuts, cutsOK     int
		realmCuts        int
		ghostCuts        int
		failures         []string
		deletedObjects   int
		survivingGhostOK int
	)
	for _, f := range files {
		name := filepath.Base(f)
		kind := "fixture"
		if strings.HasPrefix(name, "z_agree_realm") {
			kind = "realm"
		}
		res, err := checkFile(f)
		if err != nil {
			return fmt.Errorf("%s: %v", name, err)
		}
		rigs[name] = true
		ok := true
		for _, r := range res {
			cuts++
			if kind == "realm" {
				realmCuts++
			}
			deletedObjects += r.deletedObjects
			if r.ghostSurvived {
				ghostCuts++
			}
			if r.problem == "" {
				cutsOK++
			} else {
				ok = false
				failures = append(failures, fmt.Sprintf("%s rope %d: %s", name, r.rope, r.problem))
			}
		}
		if ok {
			rigsOK[name] = true
		}
	}
	_ = survivingGhostOK
	fixtureRigs, fixtureOK := 0, 0
	for n := range rigs {
		if strings.HasPrefix(n, "z_agree_fixture") {
			fixtureRigs++
			if rigsOK[n] {
				fixtureOK++
			}
		}
	}
	fmt.Printf("random riggings (test realm, ghost pairs and hidden holds): %d/%d agree\n", fixtureOK, fixtureRigs)
	fmt.Printf("levels 1-%d and %d nightly riggings (real realm): %d/%d riggings agree\n", realmMax, *days, len(rigsOK)-fixtureOK, len(rigs)-fixtureRigs)
	fmt.Printf("single-rope cuts: %d/%d agree (%d through the real realm, %d with a ghost pair still stored afterwards), %d objects deleted by the VM\n",
		cutsOK, cuts, realmCuts, ghostCuts, deletedObjects)
	if len(failures) > 0 {
		sort.Strings(failures)
		return fmt.Errorf("%d disagreements:\n  %s", len(failures), strings.Join(failures, "\n  "))
	}
	return nil
}

func tail(s string, n int) string {
	if len(s) > n {
		return "..." + s[len(s)-n:]
	}
	return s
}

// describeFunc is added to every generated filetest. It prints the names of a
// shape's things, which of them are hooks, and its ropes, in one line.
const describeFunc = `
func describe(s rigging.Shape) string {
	var names, hooks, ropes []string
	for i, d := range s.Things {
		names = append(names, d.Name)
		if d.Kind == rigging.KindHook {
			hooks = append(hooks, strconv.Itoa(i))
		}
	}
	for _, r := range s.Ropes {
		ropes = append(ropes, strconv.Itoa(r.From)+"."+strconv.Itoa(r.Slot)+"."+strconv.Itoa(r.To))
	}
	return strings.Join(names, ";") + "|" + strings.Join(hooks, ",") + "|" + strings.Join(ropes, ",")
}
`

const tail1 = `
// Output:
// x

// Realm:
// x
`

func writeRealm(dir string, level int, day int64) string {
	name := fmt.Sprintf("z_agree_realm_l%d_d%d_filetest.gno", level, day)
	src := fmt.Sprintf(`// PKGPATH: gno.land/r/test/agree
package agree

import (
	"strconv"
	"strings"
	"testing"
	"time"

	"gno.land/p/cutloose/rigging/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/r/cutloose/cutloose/v0"
)

func main(cur realm) {
	if %d != 0 {
		ctx := testing.GetContext()
		ctx.Time = time.Unix(%d*86400+3600, 0)
		testing.SetContext(ctx)
	}
	day := time.Now().Unix() / 86400
	s := rigging.LevelShape(%d, day)
	for rope := range s.Ropes {
		who := testutils.TestAddress("agree" + strconv.Itoa(rope))
		testing.SetRealm(testing.NewUserRealm(who))
		cutloose.Hang(cross(cur), who.String(), %d)
		cutloose.Cut(cross(cur), who.String(), rope)
		fall, why := rigging.Predict(s, 0, rope)
		if why != "" {
			panic(why)
		}
		var names []string
		for _, id := range fall {
			names = append(names, s.Things[id].Name)
		}
		println("AGREE", "L%d-D%d", rope, strings.Join(names, ","))
		println("SHAPE", "L%d-D%d", rope, describe(s))
	}
}
%s%s`, day, day, level, level, level, day, level, day, describeFunc, tail1)
	path := filepath.Join(dir, name)
	mustWrite(path, src)
	return path
}

func writeFixture(dir string, seed int64) string {
	name := fmt.Sprintf("z_agree_fixture_s%03d_filetest.gno", seed)
	src := fmt.Sprintf(`// PKGPATH: gno.land/r/test/agree
package agree

import (
	"strconv"
	"strings"

	"gno.land/p/cutloose/rigging/v0"
	"gno.land/r/cutloose/fixture/v0"
)

func main(cur realm) {
	seed := int64(%d)
	s := rigging.Generate(seed, rigging.Options{Ghost: true, Hidden: true, Shared: true})
	for rope := range s.Ropes {
		key := "rig" + strconv.Itoa(rope)
		fixture.Build(cross(cur), key, seed)
		fixture.Cut(cross(cur), key, rope)
		fall, why := rigging.Predict(s, 0, rope)
		if why != "" {
			panic(why)
		}
		var names []string
		for _, id := range fall {
			names = append(names, s.Things[id].Name)
		}
		println("AGREE", "S%d", rope, strings.Join(names, ","))
		println("SHAPE", "S%d", rope, describe(s))
	}
}
%s%s`, seed, seed, seed, describeFunc, tail1)
	path := filepath.Join(dir, name)
	mustWrite(path, src)
	return path
}

func mustWrite(path, s string) {
	if err := os.WriteFile(path, []byte(s), 0o644); err != nil {
		panic(err)
	}
}

type result struct {
	rope           int
	problem        string
	deletedObjects int
	ghostSurvived  bool
}

// object is one created object read from a hang's log.
type object struct {
	id, owner, typ string
	value          map[string]any
}

var (
	opLine   = regexp.MustCompile(`^([cud])\[([0-9a-f]+:\d+)\]\((-?\d+)\)`)
	finalize = regexp.MustCompile(`^finalizerealm\[`)
)

// checkFile reads one updated filetest and compares every cut with its prediction.
func checkFile(path string) ([]result, error) {
	raw, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	text := string(raw)
	oi := strings.Index(text, "\n// Output:\n")
	ri := strings.Index(text, "\n// Realm:\n")
	if oi < 0 || ri < 0 || ri < oi {
		return nil, fmt.Errorf("no Output and Realm sections: the filetest did not run to the end")
	}
	var predictions []trial
	for _, l := range strings.Split(text[oi:ri], "\n") {
		l = strings.TrimPrefix(l, "// ")
		if !strings.HasPrefix(l, "AGREE ") {
			continue
		}
		parts := strings.SplitN(l, " ", 4)
		rope, _ := strconv.Atoi(parts[2])
		exp := ""
		if len(parts) == 4 {
			exp = parts[3]
		}
		predictions = append(predictions, trial{file: path, rig: parts[1], rope: rope, expect: exp})
	}
	shapes := 0
	for _, l := range strings.Split(text[oi:ri], "\n") {
		l = strings.TrimPrefix(l, "// ")
		if !strings.HasPrefix(l, "SHAPE ") {
			continue
		}
		parts := strings.SplitN(l, " ", 4)
		if shapes >= len(predictions) || len(parts) != 4 {
			return nil, fmt.Errorf("unexpected SHAPE line: %s", l)
		}
		pieces := strings.Split(parts[3], "|")
		if len(pieces) != 3 {
			return nil, fmt.Errorf("bad SHAPE line: %s", l)
		}
		p := &predictions[shapes]
		p.names = strings.Split(pieces[0], ";")
		for _, h := range strings.Split(pieces[1], ",") {
			if h != "" {
				n, _ := strconv.Atoi(h)
				p.hooks = append(p.hooks, n)
			}
		}
		for _, r := range strings.Split(pieces[2], ",") {
			f := strings.Split(r, ".")
			if len(f) != 3 {
				continue
			}
			a, _ := strconv.Atoi(f[0])
			b, _ := strconv.Atoi(f[1])
			c, _ := strconv.Atoi(f[2])
			p.ropes = append(p.ropes, [3]int{a, b, c})
		}
		shapes++
	}
	if shapes != len(predictions) {
		return nil, fmt.Errorf("%d SHAPE lines for %d trials", shapes, len(predictions))
	}
	// the Realm section ends at the next directive, if any
	realm := text[ri+len("\n// Realm:\n"):]
	if e := strings.Index(realm, "\n// Events:"); e >= 0 {
		realm = realm[:e]
	}
	segs := splitSegments(realm)
	if len(segs) != 2*len(predictions) {
		return nil, fmt.Errorf("found %d store-log segments for %d trials (want two each: hang, cut)", len(segs), len(predictions))
	}
	var out []result
	for i, p := range predictions {
		build, cut := segs[2*i], segs[2*i+1]
		out = append(out, compare(p, build, cut))
	}
	return out, nil
}

// splitSegments cuts the store log at each finalizerealm line and drops empty
// parts. Every line is returned without its "// " comment prefix.
func splitSegments(realm string) [][]string {
	var segs [][]string
	var cur []string
	flush := func() {
		if len(cur) > 0 {
			segs = append(segs, cur)
		}
		cur = nil
	}
	for _, l := range strings.Split(realm, "\n") {
		if !strings.HasPrefix(l, "//") {
			continue
		}
		l = strings.TrimPrefix(strings.TrimPrefix(l, "//"), " ")
		if finalize.MatchString(l) {
			flush()
			continue
		}
		cur = append(cur, l)
	}
	flush()
	return segs
}

// parseObjects reads the "c[...]" blocks of a hang: each is a JSON object that
// continues until a line holding only "}".
func parseObjects(lines []string) map[string]*object {
	objs := map[string]*object{}
	for i := 0; i < len(lines); i++ {
		m := opLine.FindStringSubmatch(lines[i])
		if m == nil || m[1] != "c" || !strings.HasSuffix(lines[i], "={") {
			continue
		}
		var b strings.Builder
		b.WriteString("{")
		j := i + 1
		for ; j < len(lines) && lines[j] != "}"; j++ {
			b.WriteString(lines[j])
			b.WriteString("\n")
		}
		b.WriteString("}")
		var v map[string]any
		if err := json.Unmarshal([]byte(b.String()), &v); err != nil {
			continue
		}
		o := &object{id: m[2], value: v}
		if info, ok := v["ObjectInfo"].(map[string]any); ok {
			o.owner, _ = info["OwnerID"].(string)
		}
		objs[o.id] = o
		i = j
	}
	return objs
}

// refOf returns the object a slice or pointer value refers to, or "".
func refOf(f any) string {
	m, _ := f.(map[string]any)
	v, _ := m["V"].(map[string]any)
	base, _ := v["Base"].(map[string]any)
	id, _ := base["ObjectID"].(string)
	return id
}

// thingNames maps every object that belongs to a thing to that thing's name.
// A thing is one array of slots (one object); a slot that holds another thing
// refers to that thing's array. The rig is the one struct whose fields 4 and 5
// are the things hanging from the two hooks. The walk starts at the hooks and
// follows the shape's ropes, so the mapping comes from the stored objects and
// the shape only, never from what the predictor says.
func thingNames(objs map[string]*object, p trial) (byObject map[string]string, members map[string][]string) {
	byObject = map[string]string{}
	members = map[string][]string{}
	var rig []any
	for _, o := range objs {
		fields, ok := o.value["Fields"].([]any)
		if !ok || len(fields) != 7 {
			continue
		}
		if strings.Contains(fmt.Sprint(fields[4]), "rigging/v0.Thing") && strings.Contains(fmt.Sprint(fields[1]), "PrimitiveType") {
			rig = fields
		}
	}
	if rig == nil {
		return
	}
	obj := map[int]string{} // thing id -> object id
	hookOf := map[int]int{}
	for k, h := range p.hooks {
		hookOf[h] = k
	}
	for changed := true; changed; {
		changed = false
		for _, r := range p.ropes {
			from, slot, to := r[0], r[1], r[2]
			var ref string
			if k, isHook := hookOf[from]; isHook {
				ref = refOf(rig[4+k])
			} else if parent, ok := obj[from]; ok {
				if list, ok := objs[parent].value["List"].([]any); ok && slot < len(list) {
					ref = refOf(list[slot])
				}
			}
			if ref != "" && obj[to] == "" {
				obj[to] = ref
				changed = true
			}
		}
	}
	for id, oid := range obj {
		name := p.names[id]
		byObject[oid] = name
		members[name] = append(members[name], oid)
	}
	return
}

func compare(p trial, build, cut []string) result {
	res := result{rope: p.rope}
	objs := parseObjects(build)
	byObject, members := thingNames(objs, p)
	if len(members) == 0 {
		res.problem = "no things found in the hang's log"
		return res
	}
	deleted := map[string]bool{}
	for _, l := range cut {
		m := opLine.FindStringSubmatch(l)
		if m == nil {
			continue
		}
		switch m[1] {
		case "d":
			deleted[m[2]] = true
		case "c":
			res.problem = "the cut created an object: " + m[2]
			return res
		}
	}
	res.deletedObjects = len(deleted)
	fell := map[string]bool{}
	for oid := range deleted {
		name, ok := byObject[oid]
		if !ok {
			res.problem = "the VM deleted an object that belongs to no thing: " + oid
			return res
		}
		fell[name] = true
	}
	// a thing is swept whole or not at all
	for name := range fell {
		for _, oid := range members[name] {
			if !deleted[oid] {
				res.problem = fmt.Sprintf("%s was only partly deleted (object %s stayed)", name, oid)
				return res
			}
		}
	}
	var got []string
	for n := range fell {
		got = append(got, n)
	}
	var want []string
	if p.expect != "" {
		want = strings.Split(p.expect, ",")
	}
	sort.Strings(got)
	sort.Strings(want)
	if strings.Join(got, ",") != strings.Join(want, ",") {
		res.problem = fmt.Sprintf("the VM deleted [%s], the predictor said [%s]", strings.Join(got, ", "), strings.Join(want, ", "))
		return res
	}
	// a ghost pair that stayed: two things that were not predicted to fall
	// still have all their objects in the store
	for _, r := range p.ropes {
		for _, q := range p.ropes {
			if r[0] == q[2] && r[2] == q[0] {
				if _, ok := members[p.names[r[0]]]; ok && !fell[p.names[r[0]]] && !fell[p.names[r[2]]] {
					res.ghostSurvived = true
				}
			}
		}
	}
	return res
}
