// PKGPATH: gno.land/r/test/player
package player

import (
	"gno.land/r/cutloose/cutloose/v0"
)

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.SetLimits(cross(cur), 100, 100, 100)
}

// Error:
// only the house key may change the limits
