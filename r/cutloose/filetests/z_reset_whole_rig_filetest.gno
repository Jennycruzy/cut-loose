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
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](-130)=
//     @@ -7,23 +7,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/nt/avl/v0.Node"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "4bf2c99a5523f5e08b579a9ad6cefad4bb437a89",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "418de49af36198feb44748119ad133c384b9e934",
//     +            "Hash": "327ba9b9f2656aed2a5b5f5ae05a9cc9944b3dff",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "6fe87615a505c233f80fb616aaef4979bff2691c",
//     +                "Hash": "0d8ad48a29bd43091a2160b656056782fbe7d97f",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "6cd2b45c27ea421c95b3082782084896ad337fb4",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-747)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-245)
// finalizerealm["gno.land/r/test/player"]
