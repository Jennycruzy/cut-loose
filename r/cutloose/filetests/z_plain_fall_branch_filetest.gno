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
	cutloose.Cut(cross(cur), me, 1)
	println("cut rope 1; not reached now:", unreached(cutloose.Rig(me)))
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
// cut rope 1; not reached now: Oak barrel, Ale keg

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
//     @@ -22,6 +22,7 @@
//                  }
//              },
//              {
//     +            "N": "AgAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -36,7 +37,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "90ac020f50ec20f6d52bb1e31f9073cae5119cb3",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                      },
//                      "Length": "2",
//     @@ -66,7 +66,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "LastObjectSize": "747",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-128)=
//     @@ -5,17 +5,6 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "a36ec777e74c26b80f6b0bd61c7df4a32ec081f7",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              },
//              {
//     @@ -39,7 +28,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "LastObjectSize": "579",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "bce3ece4065fd09ae3362bcdcfd3b80562bca347",
//     +            "Hash": "a5b07a19d665c64eba80874b9414927fca2ac29b",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "a736020abe436e8eac2b494064410439ceb87f23",
//     +                    "Hash": "9e187baa4b281dc9798ee2a8705f6c2fe9333d8c",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "8d38ed677a738a9fb198646d38d336ebcc06a722",
//     +            "Hash": "9ea5689fc6ecd0a87a6a019f715778a970c1a1ea",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "5f1939e4ff60b45079e5a21f3472488ef29b8c99",
//     +                    "Hash": "6386bc4c76a55f8500dd8121705ef08ac7ac1327",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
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
//     +            "Hash": "89b20d1919925fdf2fbe9fa8afbf7b02c4167c12",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "5f68270963dd8030b0290d66a528a75199ab35de",
//     +                "Hash": "510d5bac2bd380e577d42c30c67d2f5580c4f89e",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "00ef745b6e0b655ba42aa76f896f17b40f42ae46",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-245)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
