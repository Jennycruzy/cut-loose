// PKGPATH: gno.land/r/test/player
package player

import (
	"strings"
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 3)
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
// cut rope 0; not reached now: Oak barrel, Twin lantern A, Twin lantern B, Spare keg

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](5)=
//     @@ -30,7 +30,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1fab0179fa6344c20f14cdd7fe0ab4a4c4d76d37",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38"
//                      },
//                      "Length": "1",
//     @@ -77,6 +76,7 @@
//                  }
//              },
//              {
//     +            "N": "AQAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -93,7 +93,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "LastObjectSize": "900",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-125)=
//     @@ -8,23 +8,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "0490f292d14fde9ffebd89375e7993e9689d7d16",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//              "IsEscaped": true,
//              "LastObjectSize": "356",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "52",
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
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "1ba914759a5790e45377361c8d37b71d489e159b",
//     +            "Hash": "eb9b69af11f5e4792ad928ecdfbdf97ec293872f",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "327bbb8162d37995ed2200035f7760d51019d6fa",
//     +                    "Hash": "be8b4bffaa2ce496fc424116cb646302de9de5af",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "3fd14ec888033cb15e631d306357f6b9ee4130fb",
//     +            "Hash": "55e8ad3c52144c97b4241fdce6f42633380a9435",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "cfe4ba07dadd607661887f9db7bdd50db1a3017b",
//     +                    "Hash": "219d17c146c861c9829e8d4929b3d33db11cf4dc",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "9c89a9b625ad7a922bbd1f0905203e364f8387c1",
//     +            "Hash": "0a950ea875d02d70c3dcfe5fc1b5042541a1cadc",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "0fce40f4d62a64f76bb7fee96f326004398e55d3",
//     +                "Hash": "ee9e1cba21481936cdeaf6b5cbf4d5f1d0d676e6",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "94094d4ef52c78f53ab61a974d17bd03ed68f5d8",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](5)=
//     @@ -42,7 +42,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "eb6932c5d8db4a7beb7e66455c40308f4db643ca",
//     +                    "Hash": "c20014b8da978a0e99acdcfc7885aaef6ea803a2",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41"
//                      },
//                      "Length": "1",
//     @@ -54,7 +54,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "LastObjectSize": "598",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "6d4a681bcc9e7cee4020101ff6ed58a5bca6d13f",
//     +            "Hash": "7b5fdce9815e025e7215d86b7eee4eb1446a49ca",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "15a9e7e55328e33f4d725770f4544f3f2b8209c4",
//     +                    "Hash": "e882e4fc3ceb27a527906b2b8f671fbcbb1ce05a",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "RefCount": "1"
//          }
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](-599)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-617)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-462)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
