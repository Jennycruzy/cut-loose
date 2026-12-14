// PKGPATH: gno.land/r/test/player
package player

import (
	"testing"
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 1)
}

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	testing.SetRealm(testing.NewUserRealm(address("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5")))
	cutloose.Hang(cross(cur), me, 2)
}

// Error:
// this rig belongs to someone else: use your own address as the key
