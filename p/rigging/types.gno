// Package rigging describes the tavern rafters of Cut Loose: things that
// hang from hooks and from each other, the six teaching levels, the nightly
// rigging, and a predictor for what a hold-count sweep removes.
//
// The package has no delete code. Letting go of a rope is a plain assignment;
// whatever nothing holds any more is removed by the chain when the
// transaction ends.
package rigging

// Kinds of things. A hook is an anchor: the rig itself holds it.
const (
	KindHook       = "hook"
	KindLantern    = "lantern"
	KindBarrel     = "barrel"
	KindKeg        = "keg"
	KindChandelier = "chandelier"
	KindSign       = "sign"
	KindBell       = "bell"
)

// Where a hidden hold lives. Each one is an ordinary reference kept somewhere
// else in the tavern, so the thing counts as held even with no rope above it.
const (
	WhereLedger = "ledger" // a slice: the lost-and-found ledger
	WherePocket = "pocket" // an avl tree: a gnome's pocket
	WhereRing   = "ring"   // a map: the keeper's key ring
)

// Thing is one object in the rafters. Holds are its ropes down to other
// things; a nil slot means the rope is cut.
type Thing struct {
	Kind  string
	Name  string
	ID    int
	Holds []*Thing
}

// Def names a thing in a shape. Its index in Shape.Things is its ID.
type Def struct {
	Kind string
	Name string
}

// Rope says: thing From holds thing To in slot Slot of its Holds.
// A rope's number is its index in Shape.Ropes.
type Rope struct {
	From int
	Slot int
	To   int
}

// Hidden says: thing Thing is also kept in a container outside the ropes.
type Hidden struct {
	Where string
	Key   string
	Thing int
}

// Shape is the plain description of a rigging. It holds no pointers.
type Shape struct {
	Level  int
	Title  string
	Lesson string
	Things []Def
	Ropes  []Rope
	Hidden []Hidden
}
