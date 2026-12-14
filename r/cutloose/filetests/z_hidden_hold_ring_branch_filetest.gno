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
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](5)=
//     @@ -30,7 +30,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4780a9b19d3ab498149780cbc69d74e01b57cda5",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38"
//                      },
//                      "Length": "3",
//     @@ -82,6 +81,7 @@
//                  }
//              },
//              {
//     +            "N": "AAEAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -98,7 +98,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "LastObjectSize": "1006",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61](-125)=
//     @@ -26,22 +26,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61",
//              "LastObjectSize": "617",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62",
//              "IsEscaped": true,
//              "LastObjectSize": "356",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "69",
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
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "890fe51cb85d03fc6bc5144bbaba1d1dfe27144f",
//     +            "Hash": "c80b80313b59419c9278c264e31e47ec6dfc61db",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "36d1df7d6d820124218ec2d157b3642ff82cc83b",
//     +                    "Hash": "f7929f65c5972ac158a4905cad03d9fc708742ef",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "24e179d1c9b67bc15c479e7a439aa44ac379ec08",
//     +            "Hash": "70d6e65ea3717f685e401062e12bc97922d1f91b",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "a1d2ebcb710f3e0e7882a108a7abfb228e2038d5",
//     +                    "Hash": "fea608ce0e0e701a76882a1caaac4ee91b1d191e",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "6bd87ae3c1f5bd39f2c164974dc3625dda8015be",
//     +            "Hash": "dca9ab7f9e6be616da52801e403ce2c99ddcc892",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "9bc85016a0075e1c0fd43050987b6e102d206117",
//     +                "Hash": "d81e95fa3d9e0ac424a8053e74ba7ee8d5c3990e",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "d57d00d9b355aefcddf14abc467a53be17e195cc",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "be07b6bd6538cf17b7016b4d13677de207f19d02",
//     +                    "Hash": "8473cba4a9df69e602c73041cd69670309b99a46",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61"
//                      },
//                      "Length": "2",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60",
//              "LastObjectSize": "603",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "cc0cc61630aa8477fa6820a63df50a57890f2de2",
//     +            "Hash": "0126447233096db6ef554a8fab256905bbbc39a5",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "ea9cd97e27dfbf8d25f58327c29cc2e6cb924b90",
//     +                    "Hash": "f2875137890c59d630e6e66c7025569781f22226",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "e9d713a4deecc87a8d71f7c888f9e7adaf507c9e",
//     +                    "Hash": "230f2ec37595eac4ac9a05a7f56930feced8374f",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58"
//                      },
//                      "Length": "1",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//              "LastObjectSize": "598",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d7ba406df40a2d5ade6ea891b76e61686c64da5f",
//     +            "Hash": "0909093d6311620460eaf1ded8914de338745920",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](5)=
//     @@ -32,7 +32,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1403f91e9b6ba4a6ba507e8d17768d42152801b6",
//     +                    "Hash": "419e865e2192e417baf18d1df094e7a6268926c3",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56"
//                      },
//                      "Index": "0",
//     @@ -62,7 +62,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "LastObjectSize": "837",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "RefCount": "1"
//          }
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
