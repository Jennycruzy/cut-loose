// PKGPATH: gno.land/r/test/player
package player

import (
	"strings"
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 6)
}

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.Cut(cross(cur), me, 8)
	println("cut rope 8; not reached now:", unreached(cutloose.Rig(me)))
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
// cut rope 8; not reached now:

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](5)=
//     @@ -22,6 +22,7 @@
//                  }
//              },
//              {
//     +            "N": "AAEAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -53,7 +54,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "340d10beaf12deeb1e54e9a5fd8ebd7eb3ba3db3",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55"
//                      },
//                      "Length": "2",
//     @@ -83,7 +83,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "LastObjectSize": "954",
//     -        "ModTime": "0",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](-128)=
//     @@ -21,23 +21,13 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//              "LastObjectSize": "579",
//     -        "ModTime": "0",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](5)=
//     @@ -12,7 +12,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//              "IsEscaped": true,
//              "LastObjectSize": "246",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "57",
//     +        "RefCount": "1"
//          }
//      }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "ad9a7a624f69329e756bc1717a12f554f750158a",
//     +            "Hash": "e654ba2016c03ffabf305b1155b58b2ee291fc7d",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "186accc1eaa140a67b373298b6549a801c81fad6",
//     +                    "Hash": "b2c8ef8df951e9708c1284e7e629dbb5f7d7584a",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "20e6d6230b1d13d36fc6f10ffd40a23925d5995a",
//     +            "Hash": "d6e44f56e0521d2e45db83a9e654d68afe067f3b",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "2a9433eb85f7622acfbf9df66a55fa2451d4d5f1",
//     +                    "Hash": "2629e2539a6b822f8012afc704354404d1babd58",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "41",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "2c2b796ceb7966c6f78f4b33c966d2776ba1ebf8",
//     +            "Hash": "2ed11d0098505992529d1e5cdae710654534e220",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "e76508b3bd12bd43e7623a0ccd596a6329504df9",
//     +                "Hash": "914961b3de3fce555eece5fa4c8302b1a83c3a48",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "6835e886caa4fc88a0512612040c93225a12a95d",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
