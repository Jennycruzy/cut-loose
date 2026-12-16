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
	cutloose.Reset(cross(cur), me)
	println("reset")
}

// Output:
// reset

// Realm:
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
//     -                    "Hash": "5f1939e4ff60b45079e5a21f3472488ef29b8c99",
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
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "c917953eefd1bd21f89d8b431b3b891add794d86",
//     +            "Hash": "68f5a52a6464e3caabce2b424bb8dc3cf6151269",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "5f68270963dd8030b0290d66a528a75199ab35de",
//     +                "Hash": "2a5085aac92920b274c3535b96b26c065458d7df",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "bdbc6dca2e9eb2b505bf40aac661bcef8ba33752",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-747)
// finalizerealm["gno.land/r/test/player"]
