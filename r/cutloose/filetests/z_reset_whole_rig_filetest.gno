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
//     -                    "Hash": "41801a54d972d208458f30c3eacd55837e86a21e",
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
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "021d4d30bb1c4308f07b6bc058d84639338322d2",
//     +            "Hash": "296eb6a6e34b9d547bfed71bd1f3210ee808fb8d",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "c1e72f8f605eb413581ef53bb3c004b85f91451e",
//     +                "Hash": "ee5689ffe63e634ba5747f4f759993bc85af05cf",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "8eb274b3c8dc6c984a4c9359f2d9ccfc83e699bb",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-900)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](-617)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](-596)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](-603)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-617)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-599)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-460)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-468)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](-596)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](-462)
// finalizerealm["gno.land/r/test/player"]
