// PKGPATH: gno.land/r/test/player
package player

import (
	"strings"
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 3)
}

func main(cur realm) {
	me := cur.Address().String()
	println("before reset, reached:", len(cutloose.Rig(me)) > 0)
	cutloose.Reset(cross(cur), me)
	println("reset with the twins still on their rope")
}

// unreached lists the things the realm no longer reaches, from its own JSON.
func unreached(j string) string {
	out := ""
	for {
		i := strings.Index(j, `"name":"`)
		if i < 0 {
			return out
		}
		j = j[i+8:]
		k := strings.Index(j, `"`)
		name := j[:k]
		if strings.HasPrefix(j[k:], `","reached":false`) {
			if out != "" {
				out += ", "
			}
			out += name
		}
	}
}

// Output:
// before reset, reached: true
// reset with the twins still on their rope

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](-130)=
//     @@ -7,23 +7,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/nt/avl/v0.Node"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "1756080fee3ccb161298cf02daf4b35a8eb56e7a",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "39",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "bd95d50377d772dbaf7c0e8393454b3eb655c31e",
//     +            "Hash": "d48395ec95dc6fddcd300beec99a1df9e908f29d",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "eec56560e77ec3877633f9a222d53aa29c845b37",
//     +                "Hash": "cab8b1a5ac8150c3b67c4e7f1e5a39a1e2c7346e",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "6970b6556bbfccd466c62c1ed1401dac95752713",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-379)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-614)
// finalizerealm["gno.land/r/test/player"]
