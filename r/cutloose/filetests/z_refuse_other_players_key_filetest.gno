// PKGPATH: gno.land/r/test/player
package player

import (
	"gno.land/r/cutloose/cutloose/v0"
)

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.Hang(cross(cur), "g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", 1)
}

// Error:
// this rig belongs to someone else: use your own address as the key
