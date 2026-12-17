package rigging

import (
	"strconv"
	"strings"
	"testing"
)

func names(s Shape, ids []int) string {
	var out []string
	for _, id := range ids {
		out = append(out, s.Things[id].Name)
	}
	return strings.Join(out, ",")
}

// checkShape verifies the rules every shape must keep: ropes and holds point
// at things that exist, no two ropes share a slot, every non-hook thing has a
// holder, and the rope count fits the cut mask.
func checkShape(t *testing.T, s Shape) {
	t.Helper()
	n := len(s.Things)
	if n == 0 {
		t.Fatal("no things")
	}
	if len(s.Ropes) == 0 || len(s.Ropes) > 63 {
		t.Fatalf("rope count %d does not fit the cut mask", len(s.Ropes))
	}
	held := make([]int, n)
	slots := map[string]bool{}
	names := map[string]bool{}
	hooks := 0
	for _, d := range s.Things {
		if names[d.Name] {
			t.Fatalf("name %q used twice", d.Name)
		}
		names[d.Name] = true
		if d.Kind == KindHook {
			hooks++
		}
	}
	if hooks == 0 || hooks > 2 {
		t.Fatalf("%d hooks: a rigging has one or two", hooks)
	}
	for _, rp := range s.Ropes {
		if s.Things[rp.From].Kind == KindHook && rp.Slot != 0 {
			t.Fatal("a hook holds one thing, in slot 0")
		}
		if rp.Slot < 0 || rp.Slot > 1 {
			t.Fatal("a thing has two slots")
		}
	}
	for i, rp := range s.Ropes {
		if rp.From < 0 || rp.From >= n || rp.To < 0 || rp.To >= n {
			t.Fatalf("rope %d points outside the shape", i)
		}
		if rp.From == rp.To {
			t.Fatalf("rope %d holds its own thing", i)
		}
		if s.Things[rp.To].Kind == KindHook {
			t.Fatalf("rope %d holds a hook", i)
		}
		key := strconv.Itoa(rp.From) + ":" + strconv.Itoa(rp.Slot)
		if slots[key] {
			t.Fatalf("rope %d reuses slot %s", i, key)
		}
		slots[key] = true
		held[rp.To]++
	}
	for _, h := range s.Hidden {
		if h.Thing < 0 || h.Thing >= n {
			t.Fatalf("hidden hold on a thing that does not exist")
		}
		held[h.Thing]++
	}
	for i, d := range s.Things {
		if d.Kind != KindHook && held[i] == 0 {
			t.Fatalf("%s starts with nothing holding it", d.Name)
		}
	}
}

func TestLevelsAreValid(t *testing.T) {
	for l := 1; l <= MaxLevel; l++ {
		s := LevelShape(l, 20000)
		if s.Level != l {
			t.Fatalf("level %d reports level %d", l, s.Level)
		}
		if s.Title == "" || s.Lesson == "" {
			t.Fatalf("level %d has no title or lesson", l)
		}
		checkShape(t, s)
	}
}

func TestUnknownLevelPanics(t *testing.T) {
	for _, l := range []int{0, 8, -1, 100} {
		func() {
			defer func() {
				if recover() == nil {
					t.Fatalf("level %d should panic", l)
				}
			}()
			LevelShape(l, 0)
		}()
	}
}

func TestTeachingLevelOrder(t *testing.T) {
	if HasGhost(LevelShape(1, 0)) || HasGhost(LevelShape(2, 0)) || HasGhost(LevelShape(4, 0)) || HasGhost(LevelShape(5, 0)) {
		t.Fatal("only levels 3 and 6 may hold a ghost pair")
	}
	if !HasGhost(LevelShape(3, 0)) || !HasGhost(LevelShape(6, 0)) {
		t.Fatal("levels 3 and 6 must hold a ghost pair")
	}
	if len(LevelShape(1, 0).Hidden) != 0 || len(LevelShape(2, 0).Hidden) != 0 || len(LevelShape(3, 0).Hidden) != 0 {
		t.Fatal("levels 1 to 3 have no hidden holds")
	}
	if len(LevelShape(4, 0).Hidden) == 0 {
		t.Fatal("level 4 teaches the hidden hold")
	}
}

// Every rope of every teaching level, against the answer worked out by hand.
func TestPredictTeachingLevels(t *testing.T) {
	cases := []struct {
		level int
		rope  int
		want  string
	}{
		// level 1: plain fall
		{1, 0, "Brass lantern,Oak barrel,Tin lantern,Ale keg"},
		{1, 1, "Oak barrel,Ale keg"},
		{1, 2, "Tin lantern"},
		{1, 3, "Ale keg"},
		{1, 4, "Inn sign"},
		// level 2: shared hold
		{2, 0, "Left lantern,Spare barrel"},
		{2, 1, "Right lantern"},
		{2, 2, ""},
		{2, 3, ""},
		{2, 4, "Spare barrel"},
		// level 3: ghost pair
		{3, 0, "Oak barrel,Spare keg"},
		{3, 1, ""},
		{3, 2, "Copper lantern"},
		{3, 3, ""},
		{3, 4, "Spare keg"},
		// level 4: hidden hold in the ledger
		{4, 0, "Oak barrel,Brass lantern"},
		{4, 1, "Brass lantern"},
		{4, 2, ""},
		// level 5: shared hold and a pocket
		{5, 0, "Oak barrel,Ale keg"},
		{5, 1, "Brass lantern"},
		{5, 2, ""},
		{5, 3, ""},
		{5, 4, "Ale keg"},
		// level 6: shared hold, ghost pair, key ring
		{6, 0, "Oak barrel"},
		{6, 1, "Brass lantern"},
		{6, 2, ""},
		{6, 3, ""},
		{6, 4, "Small bell"},
		{6, 5, ""},
		{6, 6, "Copper lantern"},
		{6, 7, ""},
		{6, 8, ""},
	}
	for _, c := range cases {
		s := LevelShape(c.level, 0)
		fall, why := Predict(s, 0, c.rope)
		if why != "" {
			t.Fatalf("level %d rope %d refused: %s", c.level, c.rope, why)
		}
		if got := names(s, fall); got != c.want {
			t.Errorf("level %d rope %d: fall %q, want %q", c.level, c.rope, got, c.want)
		}
	}
}

func TestPredictRefusals(t *testing.T) {
	s := LevelShape(1, 0)
	if _, why := Predict(s, 0, -1); why != "no such rope" {
		t.Fatalf("negative rope: %q", why)
	}
	if _, why := Predict(s, 0, len(s.Ropes)); why != "no such rope" {
		t.Fatalf("rope past the end: %q", why)
	}
	if _, why := Predict(s, 1<<1, 1); why != "that rope is already cut" {
		t.Fatalf("already cut: %q", why)
	}
	// rope 1 hangs from the brass lantern; cut rope 0 first and it fell with it.
	if _, why := Predict(s, 1<<0, 1); why != "that rope fell with what held it" {
		t.Fatalf("fell with parent: %q", why)
	}
}

func TestPredictSequence(t *testing.T) {
	// Level 2: cut both ropes into the chandelier, then it falls.
	s := LevelShape(2, 0)
	fall, _ := Predict(s, 1<<2, 3)
	if got := names(s, fall); got != "Chandelier" {
		t.Fatalf("second cut into the chandelier: %q", got)
	}
	// Cut the right rope first; then the left rope above the chandelier drops it too.
	fall, _ = Predict(s, 1<<1, 0)
	if got := names(s, fall); got != "Left lantern,Chandelier,Spare barrel" {
		t.Fatalf("left hook after right: %q", got)
	}
	// Level 3: both ghosts survive every cut order.
	g := LevelShape(3, 0)
	dead := Dead(g, 1<<0|1<<1)
	if dead[2] || dead[3] {
		t.Fatal("ghost pair must not be swept")
	}
	if !dead[1] || !dead[4] {
		t.Fatal("barrel and keg must be swept")
	}
}

func TestPredictOrderDoesNotMatter(t *testing.T) {
	for l := 1; l <= TeachingLevels; l++ {
		s := LevelShape(l, 0)
		n := len(s.Ropes)
		for a := 0; a < n; a++ {
			for b := 0; b < n; b++ {
				if a == b {
					continue
				}
				d1 := Dead(s, uint64(1)<<uint(a)|uint64(1)<<uint(b))
				// cut a, then predict b on top of it
				fa, why := Predict(s, uint64(1)<<uint(a), b)
				da := Dead(s, uint64(1)<<uint(a))
				if why != "" {
					continue
				}
				for _, id := range fa {
					da[id] = true
				}
				for i := range d1 {
					if d1[i] != da[i] {
						t.Fatalf("level %d ropes %d,%d: order changed the result", l, a, b)
					}
				}
			}
		}
	}
}

func TestNightlyIsSeededByDay(t *testing.T) {
	a := LevelShape(NightlyLevel, 20800)
	b := LevelShape(NightlyLevel, 20800)
	if JSONShape(a) != JSONShape(b) {
		t.Fatal("the same day must give the same rigging")
	}
	differ := 0
	for d := int64(1); d <= 30; d++ {
		if JSONShape(LevelShape(NightlyLevel, 20800+d)) != JSONShape(a) {
			differ++
		}
	}
	if differ < 25 {
		t.Fatalf("only %d of 30 other days differ", differ)
	}
	if a.Name != "Tonight’s rigging" || a.Level != NightlyLevel {
		t.Fatalf("name %q level %d", a.Name, a.Level)
	}
}

func JSONShape(s Shape) string {
	return LevelJSON(s) + names(s, nil) + Describe(s, 0, nil)
}

func TestNightlyShapesAreValidAndLoopFree(t *testing.T) {
	for day := int64(0); day < 400; day++ {
		s := LevelShape(NightlyLevel, day)
		checkShape(t, s)
		if !HasGhost(s) {
			t.Fatalf("day %d: the nightly rigging must hold a ghost pair", day)
		}
		shared := false
		for _, a := range s.Ropes {
			for _, b := range s.Ropes {
				if a.Slot != b.Slot || a.From != b.From {
					if a.To == b.To && a.From != b.From && !(a.From == b.To && b.From == a.To) {
						shared = true
					}
				}
			}
		}
		if !shared {
			t.Fatalf("day %d: the nightly rigging must hold a thing on two ropes", day)
		}
		if len(s.Hidden) < 2 {
			t.Fatalf("day %d: the nightly rigging keeps fewer than two things in a place", day)
		}
		for _, d := range s.Things {
			if strings.Contains(d.Name, "Twin") || strings.Contains(d.Name, "twin") {
				t.Fatalf("day %d: %s gives the ghost pair away", day, d.Name)
			}
		}
	}
}

func TestGenerateWithGhost(t *testing.T) {
	ghosts := 0
	for seed := int64(0); seed < 100; seed++ {
		s := Generate(seed, Options{Ghost: true, Hidden: true})
		checkShape(t, s)
		if !HasGhost(s) {
			t.Fatalf("seed %d: no ghost pair", seed)
		}
		ghosts++
	}
	if ghosts != 100 {
		t.Fatal("expected a ghost in every shape")
	}
}

func TestGenerateSizes(t *testing.T) {
	minT, maxT := 1000, 0
	for seed := int64(0); seed < 300; seed++ {
		s := Generate(seed, Options{Ghost: true, Hidden: true})
		if len(s.Things) < minT {
			minT = len(s.Things)
		}
		if len(s.Things) > maxT {
			maxT = len(s.Things)
		}
	}
	if minT < 8 || maxT > 10 {
		t.Fatalf("generated sizes %d..%d are out of the planned range", minT, maxT)
	}
}

func TestGenerateUsesEveryHiddenPlace(t *testing.T) {
	seen := map[string]bool{}
	for seed := int64(0); seed < 200; seed++ {
		for _, h := range Generate(seed, Options{Hidden: true}).Hidden {
			seen[h.Where] = true
		}
	}
	for _, w := range []string{WhereLedger, WherePocket, WhereRing} {
		if !seen[w] {
			t.Fatalf("no generated rigging used the %s", w)
		}
	}
}

func TestBuildMatchesShape(t *testing.T) {
	for l := 1; l <= MaxLevel; l++ {
		s := LevelShape(l, 20800)
		rg := Build(s, 20800)
		reached := rg.Reached(s)
		for i, ok := range reached {
			if !ok {
				t.Fatalf("level %d: %s is not reachable in a fresh rig", l, s.Things[i].Name)
			}
		}
		live := rg.Live(s)
		for n, rp := range s.Ropes {
			slot := rg.Slot(s, n)
			if slot == nil {
				t.Fatalf("level %d: rope %d has no holder", l, n)
			}
			if !Same(*slot, live[rp.To]) || *slot == nil {
				t.Fatalf("level %d: rope %v is not built", l, rp)
			}
		}
	}
}

func TestBuildPlacesHiddenHolds(t *testing.T) {
	s4 := LevelShape(4, 0)
	rg := Build(s4, 0)
	if len(rg.Ledger()) != 1 || !Same(rg.Live(s4)[s4.Hidden[0].Thing], rg.Ledger()[0]) || s4.Things[s4.Hidden[0].Thing].Name != "Ale keg" || rg.Pocket() != nil || rg.Ring() != nil {
		t.Fatal("level 4 keeps the ale keg in the ledger only")
	}
	s5 := LevelShape(5, 0)
	rg = Build(s5, 0)
	if rg.Pocket() == nil || rg.Pocket().Size() != 1 || len(rg.Ledger()) != 0 || rg.Ring() != nil {
		t.Fatal("level 5 keeps one thing in the pocket only")
	}
	if v := rg.Pocket().Get("p04"); v == nil || !Same(v.(Thing), rg.Live(s5)[s5.Hidden[0].Thing]) || s5.Things[s5.Hidden[0].Thing].Name != "Chandelier" {
		t.Fatal("the pocket holds the chandelier under its key")
	}
	s6 := LevelShape(6, 0)
	rg = Build(s6, 0)
	if rg.Ring() == nil || len(rg.Ring()) != 1 || !Same(rg.Ring()["keeper"], rg.Live(s6)[s6.Hidden[0].Thing]) || s6.Things[s6.Hidden[0].Thing].Name != "Ale keg" {
		t.Fatal("level 6 keeps the ale keg on the key ring")
	}
}

func TestBuildRefusesUnknownPlace(t *testing.T) {
	defer func() {
		if recover() == nil {
			t.Fatal("an unknown hiding place must panic")
		}
	}()
	s := LevelShape(4, 0)
	s.Hidden[0].Where = "boot"
	Build(s, 0)
}

// Letting go of a rope in memory and asking what the rig still reaches. Reach
// is not the chain's answer: a ghost pair is unreachable here and still stored
// there. The predictor says who is swept; the rig says who is reachable.
func TestReachAfterLetGo(t *testing.T) {
	s := LevelShape(3, 0)
	rg := Build(s, 0)
	*rg.Slot(s, 1) = nil // rope 1: barrel -> twin lantern A
	reach := rg.Reached(s)
	if reach[2] || reach[3] {
		t.Fatal("the twin lanterns are not reachable once the rope above them is cut")
	}
	if !reach[1] || !reach[4] {
		t.Fatal("barrel and keg are still reachable")
	}
	fall, _ := Predict(s, 0, 1)
	if len(fall) != 0 {
		t.Fatal("the predictor says nothing is swept: the twins hold each other")
	}
}

func TestHiddenHoldKeepsReach(t *testing.T) {
	s := LevelShape(4, 0)
	rg := Build(s, 0)
	*rg.Slot(s, 2) = nil // rope 2: barrel -> ale keg
	if !rg.Reached(s)[3] {
		t.Fatal("the ale keg is in the ledger and stays reachable")
	}
	rg.Ledger()[0] = nil
	if rg.Reached(s)[3] {
		t.Fatal("with the ledger entry gone the keg is unreachable")
	}
}

func TestCutMask(t *testing.T) {
	rg := &Rig{}
	for i := 0; i < 63; i++ {
		if rg.IsCut(i) {
			t.Fatalf("rope %d starts cut", i)
		}
	}
	rg.MarkCut(0)
	rg.MarkCut(5)
	rg.MarkCut(62)
	for i := 0; i < 63; i++ {
		want := i == 0 || i == 5 || i == 62
		if rg.IsCut(i) != want {
			t.Fatalf("rope %d cut=%v want %v", i, rg.IsCut(i), want)
		}
	}
}

func TestRngIsDeterministic(t *testing.T) {
	a, b := newRng(7), newRng(7)
	for i := 0; i < 50; i++ {
		if a.next() != b.next() {
			t.Fatal("same seed, different numbers")
		}
	}
	c := newRng(8)
	same := 0
	d := newRng(7)
	for i := 0; i < 50; i++ {
		if c.next() == d.next() {
			same++
		}
	}
	if same > 2 {
		t.Fatal("different seeds should give different numbers")
	}
	r := newRng(3)
	for i := 0; i < 1000; i++ {
		if v := r.n(5); v < 0 || v > 4 {
			t.Fatalf("n(5) gave %d", v)
		}
	}
}

func TestJSON(t *testing.T) {
	rg := Build(LevelShape(1, 0), 0)
	rg.MarkCut(0)
	*rg.Slot(rg.Shape(), 0) = nil
	j := rg.JSON("tok12345")
	for _, want := range []string{
		`"token":"tok12345"`, `"level":1`, `"title":"Plain fall"`,
		`"name":"Brass lantern","reached":false`,
		`"name":"Inn sign","reached":true,"holds":[]`,
		`{"rope":0,"from":0,"slot":0,"to":2,"cut":true,"live":false}`,
		`"hidden":[]`,
	} {
		if !strings.Contains(j, want) {
			t.Errorf("JSON is missing %s\n%s", want, j)
		}
	}
	if !strings.Contains(j, `"holds":[null]`) {
		t.Errorf("the beam hook should hold a null slot after the cut\n%s", j)
	}
}

func TestLevelJSON(t *testing.T) {
	j := LevelJSON(LevelShape(3, 0))
	want := `{"level":3,"name":"The oak barrel","blurb":"Two lanterns, a barrel and a keg hang in the rafters. Call what falls.","things":5,"ropes":5,"hidden":0}`
	if j != want {
		t.Fatalf("got %s", j)
	}
}

func TestNeutralNamesSayNothingOfTheRule(t *testing.T) {
	rules := []string{"ghost", "shared", "hidden", "hold", "plain fall", "pocket hold", "two hooks"}
	seen := map[string]bool{}
	for l := 1; l <= MaxLevel; l++ {
		s := LevelShape(l, 20800)
		if s.Name == "" || s.Blurb == "" {
			t.Fatalf("level %d has no neutral name or blurb", l)
		}
		if seen[s.Name] {
			t.Fatalf("name %q is used twice", s.Name)
		}
		seen[s.Name] = true
		low := strings.ToLower(s.Name + " " + s.Blurb)
		for _, w := range rules {
			if strings.Contains(low, w) {
				t.Fatalf("level %d name or blurb gives away %q: %s", l, w, low)
			}
		}
		if strings.Contains(LevelJSON(s), s.Title) || strings.Contains(LevelJSON(s), s.Lesson) {
			t.Fatalf("level %d list entry carries the rule", l)
		}
	}
}

func TestRigJSONTellsTheRuleOnlyAfterACut(t *testing.T) {
	s := LevelShape(3, 0)
	rg := Build(s, 0)
	before := rg.JSON("tok")
	if !strings.Contains(before, `"name":"The oak barrel"`) || strings.Contains(before, `"title"`) || strings.Contains(before, `"lesson"`) {
		t.Fatalf("before a cut: %s", before[:120])
	}
	rg.MarkCut(0)
	after := rg.JSON("tok")
	if !strings.Contains(after, `"title":"Ghost pair"`) || !strings.Contains(after, `"lesson":"Two things tied only`) {
		t.Fatalf("after a cut: %s", after[:200])
	}
}

func TestLayoutFitsTheDrawing(t *testing.T) {
	for l := 1; l <= MaxLevel; l++ {
		s := LevelShape(l, 20800)
		xs, ys, h := Layout(s)
		seen := map[string]bool{}
		for i := range xs {
			if xs[i] <= 0 || xs[i] >= 640 || ys[i] <= 0 || ys[i] >= h {
				t.Fatalf("level %d thing %d at %d,%d is outside 640x%d", l, i, xs[i], ys[i], h)
			}
			key := strconv.Itoa(xs[i]) + "," + strconv.Itoa(ys[i])
			if seen[key] {
				t.Fatalf("level %d: two things at %s", l, key)
			}
			seen[key] = true
		}
	}
}

func TestDraw(t *testing.T) {
	s := LevelShape(3, 0)
	svg := Draw(s, 1<<1, []bool{true, true, false, false, true})
	if !strings.HasPrefix(svg, "<svg ") || !strings.HasSuffix(svg, "</svg>") {
		t.Fatal("not an svg")
	}
	if strings.Count(svg, "<circle") != len(s.Things) || strings.Count(svg, "<line")+strings.Count(svg, "<path") != len(s.Ropes) {
		t.Fatal("one circle per thing and one line or curve per rope")
	}
	if strings.Count(svg, "<path") != 2 {
		t.Fatal("the two ropes of a twin loop are two curves")
	}
	if strings.Count(svg, "stroke-dasharray=\"4 5\"") != 1 {
		t.Fatal("exactly one cut rope is dashed")
	}
	if !strings.HasPrefix(DataURI(svg), "data:image/svg+xml;base64,") {
		t.Fatal("data uri prefix")
	}
}

func TestDescribe(t *testing.T) {
	s := LevelShape(4, 0)
	d := Describe(s, 0, []bool{true, true, false, true})
	if !strings.Contains(d, "- Oak barrel (barrel) holds Brass lantern on rope 1, Ale keg on rope 2. Reached.") {
		t.Fatalf("barrel line wrong:\n%s", d)
	}
	if strings.Contains(d, "also lists") {
		t.Fatalf("before a cut the realm does not say what a place lists:\n%s", d)
	}
	d = Describe(s, 1<<1, []bool{true, true, false, true})
	if !strings.Contains(d, "- Ale keg (keg); the ledger also lists it. Reached.") {
		t.Fatalf("keg line wrong:\n%s", d)
	}
	if !strings.Contains(d, "- Brass lantern (lantern). Not reached.") {
		t.Fatalf("lantern line wrong:\n%s", d)
	}
	d = Describe(s, 1<<1, nil)
	if !strings.Contains(d, "holds Ale keg on rope 2; it held Brass lantern on rope 1 until it was cut\n") {
		t.Fatalf("a cut rope holds nothing and should be told in the past:\n%s", d)
	}
	if strings.Contains(d, "(cut)") {
		t.Fatalf("no line may say a cut rope still holds:\n%s", d)
	}
}

// Untie lets go of everything the rig still reaches, so a pair that holds each
// other is no longer held by itself either; a pair a cut already orphaned is
// out of reach and untouched.
func TestUntieBreaksReachedLoops(t *testing.T) {
	s := LevelShape(3, 0)
	rg := Build(s, 0)
	live := rg.Live(s)
	a, b := live[2], live[3]
	rg.Untie(s)
	if len(rg.Live(s)) > 0 && rg.Live(s)[1] != nil {
		t.Fatal("untie must let go of the hook holds")
	}
	if a[0] != nil || b[0] != nil {
		t.Fatal("the twins still hold each other")
	}

	rg = Build(s, 0)
	live = rg.Live(s)
	a, b = live[2], live[3]
	*rg.Slot(s, 1) = nil // cut the rope above the twins: they are out of reach
	rg.MarkCut(1)
	rg.Untie(s)
	if a[0] == nil || b[0] == nil {
		t.Fatal("untie can not reach a pair that no hold leads to")
	}
}

func TestDrawShowsPlacesAndListsOnlyAfterACut(t *testing.T) {
	s := LevelShape(4, 0)
	before := Draw(s, 0, nil)
	if !strings.Contains(before, ">ledger</text>") || strings.Contains(before, "stroke-dasharray=\"2 5\"") {
		t.Fatal("before a cut the ledger is drawn and nothing says what it keeps")
	}
	after := Draw(s, 1<<1, nil)
	if strings.Count(after, "stroke-dasharray=\"2 5\"") != 1 {
		t.Fatal("after a cut a dotted line runs to the ale keg")
	}
	if !strings.Contains(Draw(LevelShape(6, 0), 0, nil), ">key ring</text>") {
		t.Fatal("level 6 draws its key ring")
	}
}

// no two rope numbers on a drawing sit on top of each other
func TestDrawKeepsRopeNumbersApart(t *testing.T) {
	for l := 1; l <= MaxLevel; l++ {
		svg := Draw(LevelShape(l, 20803), 0, nil)
		type pt struct{ x, y int }
		var seen []pt
		for _, part := range strings.Split(svg, "<text x=\"")[1:] {
			if !strings.Contains(part, "text-anchor=\"middle\" fill=\"#a89268\"") {
				continue
			}
			xe := strings.Index(part, "\"")
			x, _ := strconv.Atoi(part[:xe])
			ye := strings.Index(part, "y=\"")
			rest := part[ye+3:]
			y, _ := strconv.Atoi(rest[:strings.Index(rest, "\"")])
			for _, q := range seen {
				dx, dy := x-q.x, y-q.y
				if dx < 0 {
					dx = -dx
				}
				if dy < 0 {
					dy = -dy
				}
				if dx < 12 && dy < 12 {
					t.Fatalf("level %d: two rope numbers at %d,%d and %d,%d", l, x, y, q.x, q.y)
				}
			}
			seen = append(seen, pt{x, y})
		}
	}
}

func TestNoTwoThingsShareAnAdjective(t *testing.T) {
	for seed := 0; seed < 400; seed++ {
		s := Generate(int64(seed), Options{Ghost: true, Hidden: true, Shared: true, Plain: true})
		seen := map[string]bool{}
		for _, d := range s.Things {
			if d.Kind == KindHook {
				continue
			}
			w := firstWord(d.Name)
			if seen[w] {
				t.Fatalf("seed %d: two things start with %s", seed, w)
			}
			seen[w] = true
		}
	}
}

// wordCount counts the words of a text that equal word, ignoring punctuation.
func wordCount(text, word string) int {
	n := 0
	for _, w := range strings.Fields(text) {
		w = strings.Trim(w, ".,;:!?")
		if w == word {
			n++
		}
	}
	return n
}

// checkBlurb holds a blurb to the things that hang: each kind of thing is named
// with the right count, no kind that is not there is named, and no rule is hinted.
func checkBlurb(t *testing.T, label string, s Shape) {
	t.Helper()
	for _, k := range kindNouns {
		n := 0
		for _, d := range s.Things {
			if d.Kind == k.kind {
				n++
			}
		}
		last := k.one
		if i := strings.LastIndex(k.one, " "); i >= 0 {
			last = k.one[i+1:]
		}
		many := k.many[strings.LastIndex(k.many, " ")+1:]
		one, ms := wordCount(s.Blurb, last), wordCount(s.Blurb, many)
		switch {
		case n == 0 && (one > 0 || ms > 0):
			t.Fatalf("%s: the blurb names a %s that does not hang there: %s", label, k.one, s.Blurb)
		case n == 1 && (one != 1 || ms != 0):
			t.Fatalf("%s: the blurb should name one %s: %s", label, k.one, s.Blurb)
		case n >= 2 && (one != 0 || ms != 1 || !strings.Contains(strings.ToLower(s.Blurb), numberWords[n]+" "+k.many)):
			t.Fatalf("%s: the blurb should name %d %s: %s", label, n, k.many, s.Blurb)
		}
	}
	for _, bad := range []string{"twin", "ghost", "pair", "hidden", "shared", "plain", "loop", "never fall", "held even"} {
		if strings.Contains(strings.ToLower(s.Blurb+" "+s.Name), bad) {
			t.Fatalf("%s: the name or blurb gives the rule away (%s): %s / %s", label, bad, s.Name, s.Blurb)
		}
	}
	for _, d := range s.Things {
		if strings.Contains(strings.ToLower(d.Name), "twin") {
			t.Fatalf("%s: %s gives the pair away", label, d.Name)
		}
	}
	// no two things that are not hooks read alike on a short tag
	seen := map[string]bool{}
	for _, d := range s.Things {
		if d.Kind == KindHook {
			continue
		}
		if seen[ShortName(d.Name)] {
			t.Fatalf("%s: two things share the short name %s", label, ShortName(d.Name))
		}
		seen[ShortName(d.Name)] = true
	}
}

func TestBlurbsAreTrueOfWhatHangs(t *testing.T) {
	for l := 1; l <= TeachingLevels; l++ {
		checkBlurb(t, "level "+strconv.Itoa(l), LevelShape(l, 0))
	}
	for day := 0; day < 60; day++ {
		checkBlurb(t, "tonight "+strconv.Itoa(day), LevelShape(NightlyLevel, int64(20800+day)))
	}
	want := map[int]string{
		1: "Two lanterns, a barrel, a keg and an inn sign hang in the rafters. Call what falls.",
		5: "A lantern, a barrel, a keg and a chandelier hang in the rafters, and a gnome’s pocket hangs on the wall. Call what falls.",
	}
	for l, w := range want {
		if got := LevelShape(l, 0).Blurb; got != w {
			t.Fatalf("level %d blurb: %s", l, got)
		}
	}
}

func TestRigJSONSaysWhichRopesCanStillBeCut(t *testing.T) {
	s := LevelShape(3, 0)
	rg := Build(s, 0)
	if strings.Count(rg.JSON("tok"), `"live":true`) != 5 {
		t.Fatal("every rope of a fresh rig can be cut")
	}
	rg.MarkCut(1)
	*rg.Slot(s, 1) = nil // rope above the pair: the pair is out of reach
	j := rg.JSON("tok")
	if strings.Count(j, `"live":true`) != 2 || !strings.Contains(j, `"rope":2,"from":2,"slot":0,"to":3,"cut":false,"live":false`) {
		t.Fatalf("the ropes inside an orphaned pair are not live: %s", j)
	}
	if !strings.Contains(j, `"short":"Copper"`) {
		t.Fatal("each thing carries its short name")
	}
}

// Every sentence of the rig page is true after any set of cuts: a rope that is cut holds nothing,
// so a line says what a thing "holds" only through ropes that are not cut.
func TestDescribeIsTrueAfterAnyCuts(t *testing.T) {
	shapes := []Shape{}
	for l := 1; l <= 6; l++ {
		shapes = append(shapes, LevelShape(l, 0))
	}
	for d := int64(20800); d < 20830; d++ {
		shapes = append(shapes, LevelShape(NightlyLevel, d))
	}
	for _, s := range shapes {
		n := len(s.Ropes)
		masks := []uint64{0, (uint64(1) << uint(n)) - 1}
		for i := 0; i < n; i++ {
			masks = append(masks, uint64(1)<<uint(i), (uint64(1)<<uint(i+1))-1)
		}
		for _, mask := range masks {
			d := Describe(s, mask, nil)
			if strings.Contains(d, "(cut)") {
				t.Fatalf("%s: a line still says (cut):\n%s", s.Name, d)
			}
			lines := strings.Split(strings.TrimSpace(d), "\n")
			stored := Stored(s, mask)
			for i, th := range s.Things {
				line := lines[i]
				if !stored[i] && strings.Contains(line, " holds ") {
					t.Fatalf("%s: %q is deleted by the chain but the line says it holds:\n%s", s.Name, th.Name, line)
				}
				now, past := line, ""
				if k := strings.Index(line, " held "); k >= 0 {
					now, past = line[:k], line[k:]
				}
				for r, rp := range s.Ropes {
					if rp.From != i {
						continue
					}
					entry := s.Things[rp.To].Name + " on rope " + strconv.Itoa(r)
					isCut := mask&(uint64(1)<<uint(r)) != 0
					switch {
					case isCut:
						if strings.Contains(now, entry) || !strings.Contains(past, entry) || !strings.Contains(past[strings.Index(past, entry):], "until ") {
							t.Fatalf("%s: %q does not say it held the cut rope %d until it was cut:\n%s", s.Name, th.Name, r, line)
						}
					case stored[i]:
						if !strings.Contains(now, " holds ") || !strings.Contains(now, entry) {
							t.Fatalf("%s: %q does not say it holds rope %d:\n%s", s.Name, th.Name, r, line)
						}
					default:
						if !strings.Contains(past, entry) {
							t.Fatalf("%s: %q does not say it held rope %d:\n%s", s.Name, th.Name, r, line)
						}
					}
				}
			}
		}
	}
}

// the example from the live rig page: a thing the chain deleted is described in the past
func TestDescribeDeletedThingsInThePast(t *testing.T) {
	s := LevelShape(1, 0)
	cut := uint64(1) // the rope from the beam hook to the brass lantern
	reached := []bool{true, true, false, false, false, false, true}
	d := Describe(s, cut, reached)
	if !strings.Contains(d, "- Brass lantern (lantern) held Oak barrel on rope 1, Tin lantern on rope 2. Not reached.") {
		t.Fatalf("a deleted thing should be written in the past:\n%s", d)
	}
	for _, line := range strings.Split(d, "\n") {
		if strings.Contains(line, "Not reached") && strings.Contains(line, " holds ") && !strings.Contains(line, "held") {
			// only a thing the chain keeps may hold while not reached (a twin of an orphaned pair)
			t.Fatalf("%q", line)
		}
	}
	// a stranded twin is stored: it still holds its partner
	g := LevelShape(3, 0)
	tp := TwinPairs(g)[0]
	above := -1
	for n, rp := range g.Ropes {
		if rp.To == tp[0] && rp.From != tp[1] {
			above = n
		}
	}
	d = Describe(g, uint64(1)<<uint(above), make([]bool, len(g.Things)))
	if !strings.Contains(d, g.Things[tp[0]].Name+" ("+g.Things[tp[0]].Kind+") holds "+g.Things[tp[1]].Name) {
		t.Fatalf("a stranded twin still holds its partner:\n%s", d)
	}
}

func TestTonightNamesItsRules(t *testing.T) {
	for d := int64(20800); d < 20860; d++ {
		s := LevelShape(NightlyLevel, d)
		names := RuleNames(s)
		if len(names) == 0 {
			t.Fatalf("day %d names no rule", d)
		}
		hasGhost := len(TwinPairs(s)) > 0
		got := strings.Join(names, ",")
		if hasGhost != strings.Contains(got, "ghost pair") || (len(s.Hidden) > 0) != strings.Contains(got, "hidden hold") {
			t.Fatalf("day %d: rules %q do not match the rigging", d, got)
		}
	}
	if strings.Contains(LevelShape(NightlyLevel, 0).Title, "Any rule") {
		t.Fatal("tonight's title reads badly in the rule line")
	}
}

// every night, for ten years, has a shared hold, a ghost pair and a hidden hold
func TestEveryNightHasEveryRule(t *testing.T) {
	for d := int64(20800); d < 20800+3650; d++ {
		s := LevelShape(NightlyLevel, d)
		got := strings.Join(RuleNames(s), ",")
		for _, want := range []string{"shared hold", "ghost pair", "hidden hold"} {
			if !strings.Contains(got, want) {
				t.Fatalf("day %d: no %s (rules: %s)", d, want, got)
			}
		}
	}
}

// the drawing says what Describe says: a rope that is cut is red and dashed, a rope of a
// deleted thing is grey and dashed, and only a rope of a thing the chain keeps is solid
func TestDrawnRopesAgreeWithDescribe(t *testing.T) {
	shapes := []Shape{}
	for l := 1; l <= 6; l++ {
		shapes = append(shapes, LevelShape(l, 0))
	}
	for d := int64(20800); d < 20830; d++ {
		shapes = append(shapes, LevelShape(NightlyLevel, d))
	}
	for _, s := range shapes {
		n := len(s.Ropes)
		masks := []uint64{0, (uint64(1) << uint(n)) - 1}
		for i := 0; i < n; i++ {
			masks = append(masks, uint64(1)<<uint(i), (uint64(1)<<uint(i+1))-1)
		}
		for _, mask := range masks {
			stored := Stored(s, mask)
			solid, grey, red := 0, 0, 0
			for _, el := range strings.Split(Draw(s, mask, nil), "<")[1:] {
				if !strings.HasPrefix(el, "line ") && !strings.HasPrefix(el, "path ") {
					continue
				}
				switch {
				case strings.Contains(el, `stroke="#c9a66b"`):
					solid++
				case strings.Contains(el, `stroke="#6b5a45"`):
					grey++
				case strings.Contains(el, `stroke="#a33"`):
					red++
				}
			}
			wantSolid, wantGrey, wantRed := 0, 0, 0
			for i, rp := range s.Ropes {
				switch {
				case mask&(uint64(1)<<uint(i)) != 0:
					wantRed++
				case stored[rp.From]:
					wantSolid++
				default:
					wantGrey++
				}
			}
			if solid != wantSolid || grey != wantGrey || red != wantRed {
				t.Fatalf("%s, cut %b: drawn solid %d grey %d red %d, Describe says %d %d %d", s.Name, mask, solid, grey, red, wantSolid, wantGrey, wantRed)
			}
		}
	}
	// the example from the live page: level 6 with rope 0 cut, the deleted barrel's ropes are not solid
	s := LevelShape(6, 0)
	svg := Draw(s, 1, nil)
	if strings.Count(svg, `stroke="#6b5a45" stroke-width="2" stroke-dasharray="3 3"`) < 2 {
		t.Fatal("the ropes the deleted barrel held are drawn grey and dashed")
	}
	if !strings.Contains(svg, "solid: holds") || !strings.Contains(svg, "red dashed: cut") {
		t.Fatal("after a cut the drawing carries its key")
	}
	if strings.Contains(Draw(s, 0, nil), "red dashed: cut") {
		t.Fatal("before a cut there is nothing to key")
	}
}

// on every level and every night no rope number sits on another number, on a thing or on a name
func TestDrawKeepsNumbersClearOfEverything(t *testing.T) {
	shapes := []Shape{}
	for l := 1; l <= 6; l++ {
		shapes = append(shapes, LevelShape(l, 0))
	}
	for d := int64(20800); d < 20800+3650; d++ {
		shapes = append(shapes, LevelShape(NightlyLevel, d))
	}
	abs := func(n int) int {
		if n < 0 {
			return -n
		}
		return n
	}
	for _, s := range shapes {
		xs, ys, _, _ := layoutAll(s)
		spots := numberSpots(s)
		if len(spots) != len(s.Ropes) {
			t.Fatalf("%s: a number for every rope", s.Name)
		}
		for i, p := range spots {
			for j := 0; j < i; j++ {
				if abs(p.x-spots[j].x) < 14 && abs(p.y-spots[j].y) < 12 {
					t.Fatalf("%s: rope numbers %d and %d overlap", s.Name, i, j)
				}
			}
			for k := range s.Things {
				if abs(p.x-xs[k]) < 18 && abs(p.y-ys[k]) < 18 {
					t.Fatalf("%s: rope number %d sits on %s", s.Name, i, s.Things[k].Name)
				}
				l, r, tp, bt := labelBox(s, xs, ys, k)
				if p.x+8 > l && p.x-2 < r && p.y+4 > tp && p.y-4 < bt {
					t.Fatalf("%s: rope number %d sits on the name %s", s.Name, i, s.Things[k].Name)
				}
			}
		}
	}
}

// no rope, straight or curved, passes through a thing it does not end at, on any level or any of ten years of nights;
// the count of ropes that still cross the written name of another thing is logged, not hidden
func TestNoRopePassesThroughAThing(t *testing.T) {
	shapes := []Shape{}
	for l := 1; l <= 6; l++ {
		shapes = append(shapes, LevelShape(l, 0))
	}
	for d := int64(20800); d < 20800+3650; d++ {
		shapes = append(shapes, LevelShape(NightlyLevel, d))
	}
	bad, names, bent := 0, 0, 0
	for si, s := range shapes {
		xs, ys, _, h := layoutAll(s)
		boxes := make([][4]int, len(s.Things))
		for k := range s.Things {
			l, rt, tp, bt := labelBox(s, xs, ys, k)
			boxes[k] = [4]int{l, rt, tp, bt}
		}
		for i, rp := range s.Ropes {
			r := ropeShape(s, xs, ys, h, i)
			if r.curved && partner(s, i) < 0 {
				bent++
			}
			tooClose, crossesName := false, false
			for tt := 1; tt <= 99; tt += 3 {
				p := r.pointOn(tt)
				for k := range s.Things {
					if k == rp.From || k == rp.To {
						continue
					}
					dx, dy := p.x-xs[k], p.y-ys[k]
					if dx*dx+dy*dy < 20*20 {
						tooClose = true
					}
					if b := boxes[k]; p.x >= b[0] && p.x <= b[1] && p.y >= b[2] && p.y <= b[3] && !nearEnd(r, p) {
						crossesName = true
					}
				}
			}
			if tooClose {
				bad++
				t.Logf("shape %d: rope %d (loop %v, %d things) passes too close to a thing", si, i, partner(s, i) >= 0, len(s.Things))
			}
			if crossesName {
				names++
			}
		}
	}
	t.Logf("%d ropes bend around a thing; %d ropes still pass too close to a thing; %d ropes still cross a written name", bent, bad, names)
	if bad > 0 {
		t.Fatalf("%d ropes pass through a thing", bad)
	}
}

// the geometry of a drawing does not change with the cuts: only the way each rope is drawn does
func TestRopeGeometryIsTheSameBeforeAndAfterCuts(t *testing.T) {
	geometry := func(svg string) string {
		var out []string
		for _, el := range strings.Split(svg, "<")[1:] {
			if strings.HasPrefix(el, "line ") || strings.HasPrefix(el, "path ") {
				if k := strings.Index(el, " stroke="); k > 0 && !strings.Contains(el, `stroke-dasharray="2 5"`) {
					out = append(out, el[:k])
				}
			}
		}
		return strings.Join(out, "|")
	}
	for l := 1; l <= 6; l++ {
		s := LevelShape(l, 0)
		all := (uint64(1) << uint(len(s.Ropes))) - 1
		if geometry(Draw(s, 0, nil)) != geometry(Draw(s, all, nil)) || geometry(Draw(s, 0, nil)) != geometry(Draw(s, 1, nil)) {
			t.Fatalf("level %d: a cut moved a rope", l)
		}
	}
	for d := int64(20800); d < 20830; d++ {
		s := LevelShape(NightlyLevel, d)
		all := (uint64(1) << uint(len(s.Ropes))) - 1
		if geometry(Draw(s, 0, nil)) != geometry(Draw(s, all, nil)) || geometry(Draw(s, 0, nil)) != geometry(Draw(s, 1, nil)) {
			t.Fatalf("day %d: a cut moved a rope", d)
		}
	}
}
