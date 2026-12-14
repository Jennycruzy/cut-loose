package rigging

import (
	"gno.land/p/nt/avl/v0"
)

// Rig is a built rigging: the live objects a realm keeps in its state.
//
// Only the hooks, the ledger, the pocket and the ring hold things directly.
// Everything else is held by ropes, so when a rope is let go the chain
// removes whatever nothing holds any more. The rig keeps no list of all its
// things on purpose: such a list would hold every one of them for good.
type Rig struct {
	Level   int
	Seed    int64
	Hooks   []*Thing
	Ledger  []*Thing          // hidden holds kept in a slice
	Pocket  *avl.Tree         // hidden holds kept in an avl tree
	Ring    map[string]*Thing // hidden holds kept in a map
	CutMask uint64            // bit n set: rope n has been cut
	Hung    int               // rigs hung under this key on the day in Seed
}

// Build creates the live objects for a shape. Rope n of the shape is slot
// Ropes[n].Slot of thing Ropes[n].From.
func Build(s Shape, seed int64) *Rig {
	things := make([]*Thing, len(s.Things))
	for i, d := range s.Things {
		things[i] = &Thing{Kind: d.Kind, Name: d.Name, ID: i}
	}
	for _, rp := range s.Ropes {
		from := things[rp.From]
		for len(from.Holds) <= rp.Slot {
			from.Holds = append(from.Holds, nil)
		}
		from.Holds[rp.Slot] = things[rp.To]
	}
	rg := &Rig{Level: s.Level, Seed: seed}
	for i, d := range s.Things {
		if d.Kind == KindHook {
			rg.Hooks = append(rg.Hooks, things[i])
		}
	}
	for _, h := range s.Hidden {
		t := things[h.Thing]
		switch h.Where {
		case WhereLedger:
			rg.Ledger = append(rg.Ledger, t)
		case WherePocket:
			if rg.Pocket == nil {
				rg.Pocket = avl.NewTree()
			}
			rg.Pocket.Set(h.Key, t)
		case WhereRing:
			if rg.Ring == nil {
				rg.Ring = map[string]*Thing{}
			}
			rg.Ring[h.Key] = t
		default:
			panic("unknown place for a hidden hold: " + h.Where)
		}
	}
	return rg
}

// Shape returns the shape this rig was built from.
func (r *Rig) Shape() Shape {
	return LevelShape(r.Level, r.Seed)
}

// walk visits every thing the rig can still reach: from the hooks, the ledger,
// the pocket and the ring, following ropes. It stops on a thing it has seen,
// so loops are safe.
func (r *Rig) walk(visit func(t *Thing)) {
	seen := map[int]bool{}
	var stack []*Thing
	push := func(t *Thing) {
		if t != nil && !seen[t.ID] {
			seen[t.ID] = true
			stack = append(stack, t)
		}
	}
	for _, h := range r.Hooks {
		push(h)
	}
	for _, t := range r.Ledger {
		push(t)
	}
	if r.Pocket != nil {
		r.Pocket.Iterate("", "", func(key string, value any) bool {
			push(value.(*Thing))
			return false
		})
	}
	for _, t := range r.Ring {
		push(t)
	}
	for len(stack) > 0 {
		t := stack[len(stack)-1]
		stack = stack[:len(stack)-1]
		visit(t)
		for _, c := range t.Holds {
			push(c)
		}
	}
}

// Find returns the live thing with this ID, or nil when nothing the rig
// reaches has it.
func (r *Rig) Find(id int) *Thing {
	var found *Thing
	r.walk(func(t *Thing) {
		if t.ID == id {
			found = t
		}
	})
	return found
}

// Reached tells, for each of n thing IDs, whether the rig still reaches it.
func (r *Rig) Reached(n int) []bool {
	out := make([]bool, n)
	r.walk(func(t *Thing) {
		if t.ID >= 0 && t.ID < n {
			out[t.ID] = true
		}
	})
	return out
}

// IsCut reports whether rope n has been cut.
func (r *Rig) IsCut(n int) bool {
	return r.CutMask&(uint64(1)<<uint(n)) != 0
}

// MarkCut records that rope n has been cut.
func (r *Rig) MarkCut(n int) {
	r.CutMask |= uint64(1) << uint(n)
}
