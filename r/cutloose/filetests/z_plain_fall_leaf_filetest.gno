// PKGPATH: gno.land/r/test/player
package player

import (
	"strings"
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 1)
}

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.Cut(cross(cur), me, 4)
	println("cut rope 4; not reached now:", unreached(cutloose.Rig(me)))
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
// cut rope 4; not reached now: Inn sign

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-128)=
//     @@ -22,6 +22,7 @@
//                  }
//              },
//              {
//     +            "N": "EAAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -48,17 +49,6 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "1e61f7228242f24c91fc201bb0fc75bdc5563a3d",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              },
//              {}
//     @@ -66,7 +56,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "LastObjectSize": "747",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "fd11d5558c7613e14969ed6a1ba80ea2ea4137e6",
//     +            "Hash": "62abc8506faaa0f4208aa6144af8c27eb47b45ae",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4e2819964a1fb8e5d09652f39d1f8440616560eb",
//     +                    "Hash": "b2bb9c804d76de3c56d60b82dc6faa38f86f97cf",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "19db577045c32cacbc82c903bd6ae969fb8611f4",
//     +            "Hash": "277cd29d1b62fa60b19d02f3083296b08038370c",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4bf2c99a5523f5e08b579a9ad6cefad4bb437a89",
//     +                    "Hash": "619d55c4439a2f27a4320a3d7963d048745cc5ec",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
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
//     +            "Hash": "1e5c4c10dfd9342b457e9aa6670fc88c60f9bb0f",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "6fe87615a505c233f80fb616aaef4979bff2691c",
//     +                "Hash": "b9b6090c0bf38ff8d4b641b61870a90062a172b3",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "eb8fc0369e745a225ddd1aecd9bccb4d5782db99",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-245)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
