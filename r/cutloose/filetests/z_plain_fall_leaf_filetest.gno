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
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](5)=
//     @@ -30,7 +30,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "0377c96e0e7cf6cd19a4defe3d7972422c95ab3b",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38"
//                      },
//                      "Length": "2",
//     @@ -77,6 +76,7 @@
//                  }
//              },
//              {
//     +            "N": "EAAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -93,7 +93,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "LastObjectSize": "900",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](-125)=
//     @@ -8,23 +8,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "0d321a9ac3b496a0d5343252a51325164e48b5e5",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d92f2624e60c32d82eef71722e8cfa2287ba77a1",
//     +            "Hash": "96280f5006f8c862a8aeb0014c752cdb049d919c",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "d74f16ecba5f2eb1f32a4b5c3cbe459d31a48aa9",
//     +                    "Hash": "efcac7e35965a9b50f52de27695ba123e6410f63",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d532326bbdb4587a5a2dd5af63de6487b06b28e1",
//     +            "Hash": "79da986642278063ba0f29ebd913ae37ae4dec50",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "41801a54d972d208458f30c3eacd55837e86a21e",
//     +                    "Hash": "c959e7a10dad0082356dc57c088b8b0cb5783a0c",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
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
//     +            "Hash": "427c86e2af6d9e66e065a51b6179d8b5d046ca50",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "c1e72f8f605eb413581ef53bb3c004b85f91451e",
//     +                "Hash": "58c70a2889745345fc0156aa420363bf6ea4aa0e",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "f5fece73fa731cf0125d932a6f6442c8c4f12ca0",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "37f29ec6791cb0e4e14ae1ffacada46b788a9304",
//     +                    "Hash": "0a1f5fdc5f08c8e0885e1d0dfa9a1788d88eeb56",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54"
//                      },
//                      "Length": "1",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53",
//              "LastObjectSize": "596",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "0eded008df5c1e39b324c7818b96e1153c8cca0d",
//     +            "Hash": "83762385f211608d53a3074bfe8f4c09fe7a93d5",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](5)=
//     @@ -32,7 +32,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4cfaa331bf9d427218271d605f6aa90e45ddb787",
//     +                    "Hash": "1b75eb338eca54490bd6dbd2e886ca6e2b8f6e6a",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52"
//                      },
//                      "Index": "0",
//     @@ -43,7 +43,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "LastObjectSize": "617",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "RefCount": "1"
//          }
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](-462)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
