package cutloose

import (
	"strings"
	"testing"
	"time"

	"gno.land/p/cutloose/rigging/v0"
	"gno.land/p/nt/avl/v0"
	"gno.land/p/nt/testutils/v0"
)

var (
	houseAddr = testutils.TestAddress("house")
	aliceAddr = testutils.TestAddress("alice")
	bobAddr   = testutils.TestAddress("bob")
)

const dayOne = int64(20800)

// fresh puts the realm back to a known state and makes houseAddr the house.
func fresh(t *testing.T) {
	t.Helper()
	house = houseAddr
	pendingHouse = address("")
	rigs = avl.NewTree()
	own = avl.NewTree()
	stranded = 0
	perToken, perDay, ghostPerDay = 30, 400, 10
	today, usedTotal, usedGhost = 0, 0, 0
	setDay(dayOne)
}

func setDay(day int64) {
	ctx := testing.GetContext()
	ctx.Time = time.Unix(day*86400+3600, 0)
	testing.SetContext(ctx)
}

// mustPanic runs f, which must panic or abort, and checks the message. A panic
// in plain code is caught by recover; the abort of a crossing call is caught
// by revive, which also undoes what that call changed.
func mustPanic(t *testing.T, want string, f func()) {
	t.Helper()
	var local any
	r := revive(func() {
		defer func() { local = recover() }()
		f()
	})
	if r == nil {
		r = local
	}
	if r == nil {
		t.Fatalf("expected a panic containing %q, got none", want)
	}
	msg := ""
	switch v := r.(type) {
	case string:
		msg = v
	case error:
		msg = v.Error()
	}
	if !strings.Contains(msg, want) {
		t.Fatalf("panic %q does not contain %q", msg, want)
	}
}

func TestCheckToken(t *testing.T) {
	good := []string{"abcdefgh", "a1b2c3d4", "00000000", strings.Repeat("z", 32), "tavern42night"}
	for _, tok := range good {
		checkToken(tok)
	}
	bad := []string{"", "abc", "abcdefg", strings.Repeat("a", 33), "ABCDEFGH", "abcd efgh", "abcdefg!", "abcdefg-", "abcdefg_", "abcdéfgh"}
	for _, tok := range bad {
		mustPanic(t, "a token has", func() { checkToken(tok) })
	}
}

func TestHouseActsOnShortTokens(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "abcdefgh", 1)
	if rigs.Get("abcdefgh") == nil {
		t.Fatal("the house key hung no rig")
	}
	Cut(cross(cur), "abcdefgh", 0)
	Reset(cross(cur), "abcdefgh")
	if rigs.Size() != 0 {
		t.Fatal("reset should remove the rig")
	}
}

func TestHouseRefusesBadTokens(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	mustPanic(t, "8 to 32 characters", func() { Hang(cross(cur), "short", 1) })
	mustPanic(t, "only a-z and 0-9", func() { Hang(cross(cur), "UPPERCASE1", 1) })
	mustPanic(t, "8 to 32 characters", func() { Hang(cross(cur), aliceAddr.String(), 1) })
}

func TestStrangerActsOnlyOnOwnAddress(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	mustPanic(t, "belongs to someone else", func() { Hang(cross(cur), "abcdefgh", 1) })
	mustPanic(t, "belongs to someone else", func() { Hang(cross(cur), bobAddr.String(), 1) })
	Hang(cross(cur), aliceAddr.String(), 1)
	Cut(cross(cur), aliceAddr.String(), 0)
}

func TestNobodyCutsAnotherRig(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "abcdefgh", 1) // the house hangs a visitor's rig
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	Hang(cross(cur), aliceAddr.String(), 1)

	testing.SetRealm(testing.NewUserRealm(bobAddr))
	mustPanic(t, "belongs to someone else", func() { Cut(cross(cur), "abcdefgh", 0) })
	mustPanic(t, "belongs to someone else", func() { Cut(cross(cur), aliceAddr.String(), 0) })
	mustPanic(t, "belongs to someone else", func() { Reset(cross(cur), aliceAddr.String()) })

	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	mustPanic(t, "belongs to someone else", func() { Cut(cross(cur), "abcdefgh", 0) })

	testing.SetRealm(testing.NewUserRealm(houseAddr))
	// the house acts on short tokens only: a player's rig is out of its reach
	mustPanic(t, "8 to 32 characters", func() { Cut(cross(cur), aliceAddr.String(), 0) })
}

func TestHangEveryLevel(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	for l := 1; l <= rigging.MaxLevel; l++ {
		tok := "level0" + string(rune('0'+l)) + "x"
		Hang(cross(cur), tok, l)
		rg := rigFor(tok)
		if rg.Level != l {
			t.Fatalf("level %d hung as %d", l, rg.Level)
		}
		if !strings.Contains(Rig(tok), `"level":`+string(rune('0'+l))) {
			t.Fatalf("Rig JSON does not name level %d", l)
		}
		reached := rg.Reached(rg.Shape())
		for i, ok := range reached {
			if !ok {
				t.Fatalf("level %d: thing %d starts unreached", l, i)
			}
		}
	}
}

func TestHangRefusesUnknownLevel(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	for _, l := range []int{0, -3, 8, 99} {
		mustPanic(t, "level must be from 1 to 7", func() { Hang(cross(cur), "abcdefgh", l) })
	}
	if rigs.Size() != 0 || usedTotal != 0 {
		t.Fatal("a refused hang must leave no trace")
	}
}

func TestHangReplacesTheOldRig(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "abcdefgh", 1)
	first := rigFor("abcdefgh")
	Hang(cross(cur), "abcdefgh", 2)
	second := rigFor("abcdefgh")
	if first == second || second.Level != 2 || rigs.Size() != 1 {
		t.Fatal("hanging again should replace the rig under the key")
	}
}

func TestNightlyUsesTheDay(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "abcdefgh", 7)
	a := rigFor("abcdefgh")
	if a.Seed != dayOne || a.Level != 7 {
		t.Fatalf("nightly rig has seed %d level %d", a.Seed, a.Level)
	}
	setDay(dayOne + 1)
	Hang(cross(cur), "abcdefgh", 7)
	b := rigFor("abcdefgh")
	if b.Seed != dayOne+1 {
		t.Fatalf("next night has seed %d", b.Seed)
	}
	if rigging.LevelJSON(a.Shape()) == rigging.LevelJSON(b.Shape()) &&
		rigging.Describe(a.Shape(), 0, nil) == rigging.Describe(b.Shape(), 0, nil) {
		t.Fatal("two nights gave the same rigging")
	}
}

func TestCutLetsGoOfOneHold(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "abcdefgh", 1)
	rg := rigFor("abcdefgh")
	sh := rg.Shape()
	if rg.Live(sh)[2] == nil || rg.H0 == nil {
		t.Fatal("the brass lantern should hang from the beam hook")
	}
	Cut(cross(cur), "abcdefgh", 0)
	if rg.H0 != nil {
		t.Fatal("rope 0 should be let go")
	}
	if !rg.IsCut(0) || rg.IsCut(1) {
		t.Fatal("only rope 0 is marked cut")
	}
	if rg.Live(sh)[2] != nil {
		t.Fatal("nothing the rig reaches holds the brass lantern now")
	}
	if rg.Live(sh)[6] == nil {
		t.Fatal("the inn sign is on another hook and stays")
	}
}

func TestCutRefusals(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	mustPanic(t, "no rig for this key", func() { Cut(cross(cur), "abcdefgh", 0) })
	Hang(cross(cur), "abcdefgh", 1)
	mustPanic(t, "no rope -1", func() { Cut(cross(cur), "abcdefgh", -1) })
	mustPanic(t, "no rope 5", func() { Cut(cross(cur), "abcdefgh", 5) })
	Cut(cross(cur), "abcdefgh", 2)
	mustPanic(t, "already cut", func() { Cut(cross(cur), "abcdefgh", 2) })
	Cut(cross(cur), "abcdefgh", 0)
	mustPanic(t, "nothing reaches that rope", func() { Cut(cross(cur), "abcdefgh", 1) })
	if rigFor("abcdefgh").IsCut(1) {
		t.Fatal("a refused cut must not be marked")
	}
}

func TestCutSharedHoldThenLast(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "abcdefgh", 2)
	rg := rigFor("abcdefgh")
	sh := rg.Shape()
	Cut(cross(cur), "abcdefgh", 2)
	if rg.Live(sh)[4] == nil {
		t.Fatal("the chandelier is still held by the right lantern")
	}
	Cut(cross(cur), "abcdefgh", 3)
	if rg.Live(sh)[4] != nil {
		t.Fatal("with both ropes cut nothing reaches the chandelier")
	}
}

func TestResetRefusesWithoutRig(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	mustPanic(t, "no rig for this key", func() { Reset(cross(cur), "abcdefgh") })
	Hang(cross(cur), "abcdefgh", 3)
	Reset(cross(cur), "abcdefgh")
	mustPanic(t, "no rig for this key", func() { Reset(cross(cur), "abcdefgh") })
	mustPanic(t, "no rig for this key", func() { Rig("abcdefgh") })
}

func TestBudgetPerKey(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	SetLimits(cross(cur), 2, 100, 10)
	Hang(cross(cur), "abcdefgh", 1)
	Hang(cross(cur), "abcdefgh", 1)
	mustPanic(t, "this key has hung all its rigs for today", func() { Hang(cross(cur), "abcdefgh", 1) })
	Hang(cross(cur), "hgfedcba", 1) // another key is unaffected
	setDay(dayOne + 1)
	Hang(cross(cur), "abcdefgh", 1) // a new day resets the count
	if usedTotal != 1 {
		t.Fatalf("the new day should count from zero, got %d", usedTotal)
	}
}

// The per-key count rides in the key's own rig: replacing the rig carries it,
// a new day starts it again, and resetting forgets it. No second structure is
// kept, so nothing is left in storage to free later.
func TestKeyCountLivesInTheRig(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "abcdefgh", 1)
	Hang(cross(cur), "abcdefgh", 2)
	Hang(cross(cur), "abcdefgh", 3)
	if rigFor("abcdefgh").Hung != 3 {
		t.Fatalf("count %d, want 3", rigFor("abcdefgh").Hung)
	}
	setDay(dayOne + 1)
	Hang(cross(cur), "abcdefgh", 1)
	if rigFor("abcdefgh").Hung != 1 {
		t.Fatal("a new day starts the count again")
	}
	Reset(cross(cur), "abcdefgh")
	Hang(cross(cur), "abcdefgh", 1)
	if rigFor("abcdefgh").Hung != 1 {
		t.Fatal("a reset forgets the count")
	}
}

func TestBudgetPerDay(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	SetLimits(cross(cur), 10, 3, 10)
	Hang(cross(cur), "keynumber1", 1)
	Hang(cross(cur), "keynumber2", 1)
	Hang(cross(cur), "keynumber3", 1)
	mustPanic(t, "the tavern has hung all its rigs for today", func() { Hang(cross(cur), "keynumber4", 1) })
	if rigs.Size() != 3 {
		t.Fatal("the refused hang must not leave a rig")
	}
	setDay(dayOne + 1)
	Hang(cross(cur), "keynumber4", 1)
}

func TestGhostCap(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	SetLimits(cross(cur), 10, 100, 2)
	Hang(cross(cur), "keynumber1", 3)
	Hang(cross(cur), "keynumber2", 6)
	mustPanic(t, "the ghost levels are full for today", func() { Hang(cross(cur), "keynumber3", 3) })
	Hang(cross(cur), "keynumber3", 1)                                                                 // levels without a ghost pair are not capped
	mustPanic(t, "the ghost levels are full for today", func() { Hang(cross(cur), "keynumber4", 7) }) // tonight holds a pair too
	setDay(dayOne + 1)
	Hang(cross(cur), "keynumber3", 3)
}

func TestRefusedHangKeepsTheOldRig(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	SetLimits(cross(cur), 1, 100, 10)
	Hang(cross(cur), "abcdefgh", 2)
	mustPanic(t, "all its rigs for today", func() { Hang(cross(cur), "abcdefgh", 1) })
	if rigFor("abcdefgh").Level != 2 {
		t.Fatal("a refused hang must keep the rig that was there")
	}
}

func TestSetLimitsIsHouseOnly(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	mustPanic(t, "only the house key", func() { SetLimits(cross(cur), 5, 5, 5) })
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	mustPanic(t, "at least 1", func() { SetLimits(cross(cur), 0, 5, 5) })
	mustPanic(t, "at least 1", func() { SetLimits(cross(cur), 5, -1, 5) })
	mustPanic(t, "at least 1", func() { SetLimits(cross(cur), 5, 5, -1) })
	SetLimits(cross(cur), 5, 6, 0)
	if perToken != 5 || perDay != 6 || ghostPerDay != 0 {
		t.Fatal("limits not set")
	}
	mustPanic(t, "the ghost levels are full", func() { Hang(cross(cur), "abcdefgh", 3) })
}

func TestHouseHandOverIsTwoSteps(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	mustPanic(t, "only the house key", func() { ProposeHouse(cross(cur), aliceAddr) })
	mustPanic(t, "not offered", func() { AcceptHouse(cross(cur)) })
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	mustPanic(t, "not a valid address", func() { ProposeHouse(cross(cur), address("")) })
	ProposeHouse(cross(cur), bobAddr)
	if House() != houseAddr.String() {
		t.Fatal("an offer alone must not move the house")
	}
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	mustPanic(t, "not offered", func() { AcceptHouse(cross(cur)) })
	testing.SetRealm(testing.NewUserRealm(bobAddr))
	AcceptHouse(cross(cur))
	if House() != bobAddr.String() {
		t.Fatal("house not handed over")
	}
	mustPanic(t, "not offered", func() { AcceptHouse(cross(cur)) })
	Hang(cross(cur), "abcdefgh", 1)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	mustPanic(t, "belongs to someone else", func() { Hang(cross(cur), "abcdefgh", 1) })
}

func TestDayLimitZeroPausesTheHouse(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	SetLimits(cross(cur), 5, 0, 0)
	mustPanic(t, "the tavern has hung all its rigs", func() { Hang(cross(cur), "abcdefgh", 1) })
	if !strings.Contains(Limits(), `"leftToday":0`) {
		t.Fatal("a paused house shows nothing left")
	}
}

func TestLimitsNeverShowNegative(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "keynumber1", 3)
	Hang(cross(cur), "keynumber2", 3)
	SetLimits(cross(cur), 5, 1, 1)
	if !strings.Contains(Limits(), `"leftToday":0,"ghostLeftToday":0`) {
		t.Fatalf("limits below today's use must show 0: %s", Limits())
	}
}

// A stranger who hangs and resets over and over runs into their own limit and
// never uses up the house's.
func TestStrangerCannotBlockTheHouse(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	me := aliceAddr.String()
	for i := 0; i < perToken; i++ {
		Hang(cross(cur), me, 3)
		Reset(cross(cur), me)
	}
	mustPanic(t, "this key has hung all its rigs for today", func() { Hang(cross(cur), me, 3) })
	if usedTotal != 0 || usedGhost != 0 {
		t.Fatalf("a stranger used the tavern's counters: %d %d", usedTotal, usedGhost)
	}
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	for i := 0; i < ghostPerDay; i++ {
		Hang(cross(cur), "abcdefgh", 3)
	}
	// the house's own ghost cap still holds, and is the house's alone
	mustPanic(t, "the ghost levels are full", func() { Hang(cross(cur), "hgfedcba", 6) })
}

func TestStrangerCountSurvivesReset(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	me := aliceAddr.String()
	Hang(cross(cur), me, 1)
	Reset(cross(cur), me)
	Hang(cross(cur), me, 1)
	Reset(cross(cur), me)
	Hang(cross(cur), me, 1)
	if ownCount(me, dayOne).N != 3 {
		t.Fatalf("count %d, want 3: a reset must not clear it", ownCount(me, dayOne).N)
	}
	testing.SetRealm(testing.NewUserRealm(bobAddr))
	Hang(cross(cur), bobAddr.String(), 1)
	if ownCount(bobAddr.String(), dayOne).N != 1 {
		t.Fatal("another address counts on its own")
	}
	setDay(dayOne + 1)
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	Hang(cross(cur), me, 1)
	if ownCount(me, dayOne+1).N != 1 {
		t.Fatal("a new day starts the count again")
	}
}

func TestLimitsJSON(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	got := Limits()
	if got != `{"day":20800,"perKey":30,"perDay":400,"leftToday":400,"ghostLeftToday":10}` {
		t.Fatalf("fresh limits: %s", got)
	}
	Hang(cross(cur), "abcdefgh", 3)
	got = Limits()
	if got != `{"day":20800,"perKey":30,"perDay":400,"leftToday":399,"ghostLeftToday":9}` {
		t.Fatalf("after one ghost hang: %s", got)
	}
	setDay(dayOne + 1)
	if !strings.Contains(Limits(), `"leftToday":400`) {
		t.Fatal("a new day shows the full budget")
	}
}

func TestLevelsJSON(t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	j := Levels()
	if !strings.HasPrefix(j, `{"day":20800,"levels":[{"level":1,"name":"The brass lantern"`) {
		t.Fatalf("unexpected start: %s", j[:80])
	}
	if strings.Count(j, `{"level":`) != 7 {
		t.Fatal("seven levels expected")
	}
	if strings.Contains(j, "ghost") {
		t.Fatal("the level list must not say which levels hold a ghost pair")
	}
	if !strings.Contains(j, `"name":"Tonight’s rigging"`) {
		t.Fatal("level 7 should be tonight's rigging")
	}
}

func TestRenderPages(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	home := Render("")
	for _, want := range []string{"# Cut Loose", "never deletes an object", "level/1", "level/7"} {
		if !strings.Contains(home, want) {
			t.Fatalf("home page lacks %q", want)
		}
	}
	lvl := Render("level/3")
	if !strings.Contains(lvl, "# Level 3: The oak barrel") || !strings.Contains(lvl, "![level 3](data:image/svg+xml;base64,") {
		t.Fatal("level page lacks its title or drawing")
	}
	for _, rule := range []string{"Ghost pair", "Plain fall", "Shared hold", "Hidden hold", "Two hooks", "The whole tavern", "never fall"} {
		if strings.Contains(home, rule) || strings.Contains(lvl, rule) {
			t.Fatalf("the home or level page names the rule %q before any cut", rule)
		}
	}
	if !strings.Contains(home, "[1. The brass lantern]") {
		t.Fatal("the home page lists the neutral names")
	}
	if !strings.Contains(Render("level/9"), "No such level") || !strings.Contains(Render("level/x"), "No such level") {
		t.Fatal("bad level pages say so")
	}
	if !strings.Contains(Render("nowhere"), "Not found") {
		t.Fatal("unknown paths say so")
	}
	if !strings.Contains(Render("rig/abcdefgh"), "No rig") || !strings.Contains(Render("?t=abcdefgh"), "No rig") {
		t.Fatal("a missing rig says so")
	}

	Hang(cross(cur), "abcdefgh", 4)
	if pre := Render("rig/abcdefgh"); strings.Contains(pre, "Hidden hold") || strings.Contains(pre, "The rule it shows") || !strings.Contains(pre, "# The ledger") {
		t.Fatalf("a rig page before any cut names the rule:\n%s", pre)
	}
	Cut(cross(cur), "abcdefgh", 0)
	for _, p := range []string{"rig/abcdefgh", "?t=abcdefgh", "rig?t=abcdefgh", "/?x=1&t=abcdefgh"} {
		page := Render(p)
		if !strings.Contains(page, "# The ledger") || !strings.Contains(page, "The rule it shows: Hidden hold.") || !strings.Contains(page, "Ropes cut: 1 of 3") {
			t.Fatalf("rig page for %q is wrong:\n%s", p, page)
		}
		if !strings.Contains(page, "- Oak barrel (barrel) held Brass lantern on rope 1, Ale keg on rope 2. Not reached.") ||
			!strings.Contains(page, "- Ale keg (keg); the ledger also lists it. Reached.") {
			t.Fatalf("rig page for %q lists the wrong state:\n%s", p, page)
		}
	}
}

func TestStrandedCountsOnlyOrphanedPairs(cur realm, t *testing.T) {
	fresh(t)
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	Hang(cross(cur), "keynumber1", 3)
	Cut(cross(cur), "keynumber1", 4) // the spare keg: no pair is left out of reach
	if stranded != 0 || Stranded() != `{"pairs":0}` {
		t.Fatal("a cut that leaves the twins reachable strands nothing")
	}
	Cut(cross(cur), "keynumber1", 1) // the rope above the twins
	if stranded != 1 || Stranded() != `{"pairs":1}` {
		t.Fatal("cutting the rope above the twins strands the pair")
	}
	Reset(cross(cur), "keynumber1")
	Hang(cross(cur), "keynumber1", 3)
	Cut(cross(cur), "keynumber1", 3) // the loop rope
	Cut(cross(cur), "keynumber1", 1) // then the rope above: nothing is left to strand
	if stranded != 1 {
		t.Fatal("twins that were untied first are swept, not stranded")
	}
}
