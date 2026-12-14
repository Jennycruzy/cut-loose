// PKGPATH: gno.land/r/test/player
package player

import (
	"gno.land/r/cutloose/cutloose/v0"
)

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	for i := 0; i < 31; i++ {
		cutloose.Hang(cross(cur), me, 1)
	}
}

// Error:
// this key has hung all its rigs for today
