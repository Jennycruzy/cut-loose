// PKGPATH: gno.land/r/test/player
package player

import (
	"strconv"
	"testing"
	"gno.land/p/nt/testutils/v0"
	"gno.land/r/cutloose/cutloose/v0"
)

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	for i := 0; i < 61; i++ {
		who := testutils.TestAddress("player" + strconv.Itoa(i))
		testing.SetRealm(testing.NewUserRealm(who))
		cutloose.Hang(cross(cur), who.String(), 3)
	}
}

// Error:
// the ghost levels are full for today
