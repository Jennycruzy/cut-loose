// Package fixture is a realm used only by the agreement test. It builds
// random riggings, including ghost pairs, that the real realm never offers,
// and lets go of one rope with the same single line the real realm uses.
// It holds no rules of its own and is never deployed.
package fixture

import (
	"gno.land/p/cutloose/rigging/v0"
	"gno.land/p/nt/avl/v0"
)

type entry struct {
	rig   *rigging.Rig
	shape rigging.Shape
}

var entries = avl.NewTree()

// Build hangs the random rigging for a seed under a key.
func Build(cur realm, key string, seed int64) {
	shape := rigging.Generate(seed, rigging.Options{Ghost: true, Hidden: true, Shared: true})
	entries.Set(key, &entry{rig: rigging.Build(shape, seed), shape: shape})
}

// Cut lets go of one rope of the rigging under a key.
func Cut(cur realm, key string, rope int) {
	e := entries.Get(key).(*entry)
	slot := e.rig.Slot(e.shape, rope)
	if slot == nil {
		panic("nothing reaches that rope from the rafters any more, so cutting it changes nothing")
	}
	*slot = nil // the one line, as in the real realm
}
