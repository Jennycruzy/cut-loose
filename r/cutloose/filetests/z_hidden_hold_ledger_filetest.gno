// PKGPATH: gno.land/r/test/player
package player

import (
	"strings"
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 4)
}

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.Cut(cross(cur), me, 0)
	println("cut rope 0; not reached now:", unreached(cutloose.Rig(me)))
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
// cut rope 0; not reached now: Oak barrel, Brass lantern

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-128)=
//     @@ -22,6 +22,7 @@
//                  }
//              },
//              {
//     +            "N": "AQAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -31,17 +32,6 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "c26e88b53108eb503aa301a38d1411bb7a582420",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50"
//     -                },
//     -                "Length": "2",
//     -                "Maxcap": "2",
//     -                "Offset": "0"
//                  }
//              },
//              {
//     @@ -75,7 +65,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "LastObjectSize": "823",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](5)=
//     @@ -12,7 +12,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52",
//              "IsEscaped": true,
//              "LastObjectSize": "246",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "53",
//     +        "RefCount": "1"
//          }
//      }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "3209174ec7e2dd291e4e9c15b7e7882f026de51b",
//     +            "Hash": "bac5bb57abc7df1129726fd69ae6a3be37cd2591",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "af73c024d8801f99b267f692e7fa2081cfea7bc2",
//     +                    "Hash": "4438ffd17a0cbb708715ee579ea08d0a99fd70c8",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "df4c022d0841ac2df08dd14640e034527de1b86c",
//     +            "Hash": "32f7599a5ff42cc7c206653e8f39bdbe39c7964f",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "d910cf8a8ca641c413099a433876fce08d9a4985",
//     +                    "Hash": "3ee74468533ec878c9e8e7ff0933640ba2e93cc1",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "41",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "71dc2554bf43cf4b3f6e6e8dcd4d58670ee52110",
//     +            "Hash": "7c88a9a4b4cbdd3c41daac0e06b58e5b2adbc429",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "d500757d2b4bf8ba41586e1f803b16d62d447bf6",
//     +                "Hash": "8229c21e0075c06d65823eac8635d3f8f18752d2",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "812cb4c9128b885f5b7d7d6113d8fcf548000acb",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-245)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
