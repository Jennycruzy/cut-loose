// PKGPATH: gno.land/r/test/player
package player

import (
	"gno.land/r/cutloose/cutloose/v0"
)

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.SetHouse(cross(cur), cur.Address())
}

// Error:
// only the house key may hand over the house
