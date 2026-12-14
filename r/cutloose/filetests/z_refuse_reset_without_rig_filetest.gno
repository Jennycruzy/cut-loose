// PKGPATH: gno.land/r/test/player
package player

import (
	"gno.land/r/cutloose/cutloose/v0"
)

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.Reset(cross(cur), me)
}

// Error:
// there is no rig for this key: hang one first
