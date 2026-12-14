// PKGPATH: gno.land/r/test/player
package player

import (
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 1)
}

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.Cut(cross(cur), me, 0)
	cutloose.Cut(cross(cur), me, 1)
}

// Error:
// that rope is gone: what held it has already fallen
