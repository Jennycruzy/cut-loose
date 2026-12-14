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
	cutloose.Cut(cross(cur), me, 2)
	println("cut rope 2; not reached now:", unreached(cutloose.Rig(me)))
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
// cut rope 2; not reached now:

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](5)=
//     @@ -30,7 +30,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "6df1791d5bad21b91630734d540598d5c56f65c0",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38"
//                      },
//                      "Length": "1",
//     @@ -88,6 +87,7 @@
//                  }
//              },
//              {
//     +            "N": "BAAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -104,7 +104,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "LastObjectSize": "1033",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-125)=
//     @@ -27,22 +27,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "LastObjectSize": "617",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "IsEscaped": true,
//              "LastObjectSize": "356",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "49",
//     +        "RefCount": "1"
//          },
//          "Value": {
//              "T": {
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "52d11a5b973863f15e4612929683eee09e004bcf",
//     +            "Hash": "db43e4056c20171c6a6e92603d8c9724f649f78b",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "6feca99db04a0c227a4484ea20fd4f123e9ce9a0",
//     +                    "Hash": "e0a6ebe9bb942b7590fc17e5c485ab4e370b26e9",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d04d82a13921979b7a4b904df9cce3cb66b43d69",
//     +            "Hash": "23dffc7efcf9eb63aa17a35388a736367dae7276",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "7f3cf83a12cd2a307f5c173a1e2a55c8c42e0e78",
//     +                    "Hash": "1c10190d3af84459aa75c99af9a01742ac63435d",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "9d9f272f446d1915fb4549d6ee646c23c86e2b39",
//     +            "Hash": "b80e59066e98f3797578129282052994e8b9b056",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "bb3d86b91a01e8a7620693887995fc38aa0c3338",
//     +                "Hash": "7fd6846af5ca4f70cbe0a259e129cee747ccc29b",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "190f4a270d9c4c936c59e43ce88d164817f0a472",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "0651b92e734ef49f9a9fc57953e5ff56b0d0d2a5",
//     +                    "Hash": "8f8f1eb2d986ec37aa4fc7d15c369ff1dfdb7bdc",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//                      },
//                      "Length": "2",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//              "LastObjectSize": "599",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "9d120a03325caae6626358afd457a7164fa1e1d8",
//     +            "Hash": "bebfd8aeba897bf4773da7ce53744a154ef22a3f",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "47d2d4324356cc4bfe9c4deee893fcc71a5d808e",
//     +                    "Hash": "ba41063f461f398b0ac0975d47b4e5bc3c88536a",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](5)=
//     @@ -42,7 +42,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "baedc14e5ad13e51b13cd75c254a99094d5043f0",
//     +                    "Hash": "5f5826906a1f2ad2f84c11d97935d36ffedd78a1",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41"
//                      },
//                      "Length": "1",
//     @@ -54,7 +54,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "LastObjectSize": "599",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "23e53664ff981dac5c4f9607360b74a7934201c5",
//     +            "Hash": "99f618799ea13c9fb9c7dd5533957ec697e15d05",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "fa9a76d5b5353c603910fa9e2ec037bb7710dd91",
//     +                    "Hash": "9bf91fd2b4eec98387f293486c3555393977a338",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "49",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "RefCount": "1"
//          }
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
