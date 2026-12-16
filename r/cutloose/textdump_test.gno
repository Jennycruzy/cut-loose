package cutloose

import (
	"strconv"
	"strings"
	"testing"

	"gno.land/p/cutloose/rigging/v0"
)

// Every string the realm can show a person, printed in order, so it can be read as one text.
// Run it with: gno test -v -run TestTextDump ./r/cutloose   (the lines start with "DUMP ")

func dumpLine(s string) {
	for _, l := range strings.Split(s, "\n") {
		println("DUMP " + l)
	}
}

// noPictures replaces the embedded drawings, which are data, by a note of what they hold.
func noPictures(s string) string {
	for {
		i := strings.Index(s, "(data:image/svg+xml;base64,")
		if i < 0 {
			return s
		}
		j := strings.Index(s[i:], ")")
		s = s[:i] + "(drawing of the rig)" + s[i+j+1:]
	}
}

// picture prints the drawing on a page as a line "SVG <label><tab><data uri>", for turning into images
func picture(label, page string) {
	i := strings.Index(page, "(data:image/svg+xml;base64,")
	if i < 0 {
		return
	}
	i++
	j := strings.Index(page[i:], ")")
	println("SVG " + label + "\t" + page[i:i+j])
}

// attempt runs f and tells what it panicked with, or "" when it did not.
func attempt(f func()) string {
	var local any
	r := revive(func() {
		defer func() { local = recover() }()
		f()
	})
	if r == nil {
		r = local
	}
	if r == nil {
		return ""
	}
	switch v := r.(type) {
	case string:
		return v
	case error:
		return v.Error()
	}
	return "(a panic with no text)"
}

// give away words: a page before any cut may not name a rule or say what a place lists
var giveAways = []string{"Ghost pair", "ghost pair", "hidden hold", "shared hold", "Hidden hold", "Shared hold", "Plain fall", "also lists", "rule it shows", "mixes these rules", "never fall", "stay, even"}

func TestTextDump(cur realm, t *testing.T) {
	fresh(t)
	ghostPerDay, perDay = 100000, 100000
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	dumpLine("##### HOME\n" + noPictures(Render("")))
	for _, w := range giveAways {
		if strings.Contains(Render(""), w) {
			t.Fatalf("the home page says %q", w)
		}
	}
	for l := 1; l <= rigging.MaxLevel; l++ {
		for _, w := range giveAways {
			if strings.Contains(Render("level/"+strconv.Itoa(l)), w) {
				t.Fatalf("level page %d says %q", l, w)
			}
		}
		dumpLine("##### LEVEL PAGE " + strconv.Itoa(l) + "\n" + noPictures(Render("level/"+strconv.Itoa(l))))
	}
	dumpLine("##### PAGES THAT DO NOT EXIST\n" + Render("level/0") + "\n--\n" + Render("level/8") + "\n--\n" + Render("nothing/here") + "\n--\n" + Render("rig/abcdefgh"))
	dumpLine("##### Levels()\n" + Levels())
	dumpLine("##### Limits()\n" + Limits())
	dumpLine("##### Stranded()\n" + Stranded())
	dumpLine("##### House()\n" + House())

	// every level, and five nights of tonight's rigging: before any cut, and after every cut in turn
	type run struct {
		level int
		day   int64
	}
	var runs []run
	for l := 1; l <= 6; l++ {
		runs = append(runs, run{l, dayOne})
	}
	for d := int64(0); d < 5; d++ {
		runs = append(runs, run{7, dayOne + d})
	}
	for _, order := range []string{"in order", "last rope first"} {
		for _, rn := range runs {
			setDay(rn.day)
			tok := "dumptoken" + strconv.Itoa(rn.level) + strconv.Itoa(int(rn.day-dayOne))
			Hang(cross(cur), tok, rn.level)
			head := "##### LEVEL " + strconv.Itoa(rn.level) + " DAY " + strconv.Itoa(int(rn.day)) + ", ropes cut " + order
			pre := noPictures(Render("rig/" + tok))
			for _, w := range giveAways {
				if strings.Contains(pre, w) {
					t.Fatalf("%s: the page before any cut says %q:\n%s", head, w, pre)
				}
			}
			dumpLine(head + ": before any cut\n" + Rig(tok) + "\n--\n" + pre)
			picName := "L" + strconv.Itoa(rn.level) + "-d" + strconv.Itoa(int(rn.day-dayOne)) + "-" + strings.ReplaceAll(order, " ", "_")
			picture(picName+"-cut0", Render("rig/"+tok))
			n := len(rigFor(tok).Shape().Ropes)
			cuts := 0
			for k := 0; k < n; k++ {
				rope := k
				if order != "in order" {
					rope = n - 1 - k
				}
				msg := attempt(func() { Cut(cross(cur), tok, rope) })
				if msg != "" {
					dumpLine("-- cut rope " + strconv.Itoa(rope) + " refused: " + msg)
					continue
				}
				cuts++
				if page := Render("rig/" + tok); strings.Contains(page, "(cut)") || strings.Contains(page, "Any rule") {
					t.Fatalf("%s: a page still reads badly:\n%s", head, noPictures(page))
				}
				dumpLine(head + ": after cut " + strconv.Itoa(cuts) + " (rope " + strconv.Itoa(rope) + ")\n" + Rig(tok) + "\n--\n" + noPictures(Render("rig/"+tok)))
				picture(picName+"-cut"+strconv.Itoa(cuts), Render("rig/"+tok))
			}
			dumpLine("-- Stranded() now " + Stranded())
			Reset(cross(cur), tok)
		}
	}

	// every refusal the realm can make
	dumpLine("##### REFUSALS")
	tok := "refusetoken1"
	say := func(what string, f func()) { dumpLine(what + " -> " + attempt(f)) }
	say("Hang level 0", func() { Hang(cross(cur), tok, 0) })
	say("Hang level 8", func() { Hang(cross(cur), tok, 8) })
	say("Hang with a short token", func() { Hang(cross(cur), "short", 1) })
	say("Hang with capital letters", func() { Hang(cross(cur), "UPPERCASE1", 1) })
	say("Cut with no rig", func() { Cut(cross(cur), tok, 0) })
	Hang(cross(cur), tok, 3)
	say("Cut rope -1", func() { Cut(cross(cur), tok, -1) })
	say("Cut rope 99", func() { Cut(cross(cur), tok, 99) })
	Cut(cross(cur), tok, 1)
	say("Cut the same rope again", func() { Cut(cross(cur), tok, 1) })
	say("Cut a rope nothing reaches", func() { Cut(cross(cur), tok, 2) })
	say("Reset with no rig", func() { Reset(cross(cur), "refusetoken2") })
	say("Read a rig that is not there", func() { Rig("refusetoken2") })
	testing.SetRealm(testing.NewUserRealm(aliceAddr))
	say("a stranger cuts the house's rig", func() { Cut(cross(cur), tok, 0) })
	say("a stranger resets the house's rig", func() { Reset(cross(cur), tok) })
	say("a stranger hangs on a short token", func() { Hang(cross(cur), tok, 1) })
	say("a stranger sets the limits", func() { SetLimits(cross(cur), 1, 1, 1) })
	say("a stranger offers the house", func() { ProposeHouse(cross(cur), bobAddr) })
	say("a stranger accepts a house nobody offered", func() { AcceptHouse(cross(cur)) })
	testing.SetRealm(testing.NewUserRealm(houseAddr))
	say("the house sets a key limit of 0", func() { SetLimits(cross(cur), 0, 1, 1) })
	say("the house offers the house to nothing", func() { ProposeHouse(cross(cur), address("")) })
	// the daily caps
	perToken = 1
	today, usedTotal, usedGhost = 0, 0, 0
	Reset(cross(cur), tok)
	Hang(cross(cur), tok, 1)
	say("a house key hangs a second rig past its own cap", func() { Hang(cross(cur), tok, 1) })
	perToken, perDay, ghostPerDay = 30, 1, 100000
	today, usedTotal, usedGhost = 0, 0, 0
	Hang(cross(cur), "refusetoken3", 1)
	say("the tavern is out of rigs for the day", func() { Hang(cross(cur), "refusetoken4", 1) })
	perDay, ghostPerDay = 400, 1
	today, usedTotal, usedGhost = 0, 0, 0
	Hang(cross(cur), "refusetoken5", 3)
	say("the ghost levels are used up for the day", func() { Hang(cross(cur), "refusetoken6", 3) })
	say("level 99 through the package", func() { rigging.LevelShape(99, 0) })
}
