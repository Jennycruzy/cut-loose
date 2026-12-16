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
//     -                    "Hash": "989dca6dd14371c432016f8f2123b1f4e1b937bf",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "41",
//     +        "ModTime": "54",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "90f53451e3b923db4f304aeebae8f52fcaca6420",
//     +            "Hash": "f51eb40094d3dac27cad2e338a7fc12c8039f335",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "cf6f7789c46a1477e4accae7115cd705bbf1a6bd",
//     +                "Hash": "1a53e85f3f714f86a2b8f82991532e373579625c",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "9ce7b845ed3d33310a9330f14c45023e7f06a5a8",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-747)
// finalizerealm["gno.land/r/test/player"]
