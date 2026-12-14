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
	cutloose.Cut(cross(cur), me, 0)
	println("cut rope 0; not reached now:", unreached(cutloose.Rig(me)))
	cutloose.Cut(cross(cur), me, 1)
	println("cut rope 1; not reached now:", unreached(cutloose.Rig(me)))
	cutloose.Cut(cross(cur), me, 5)
	println("cut rope 5; not reached now:", unreached(cutloose.Rig(me)))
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
// cut rope 0; not reached now: Oak barrel, Twin lantern A, Twin lantern B
// cut rope 1; not reached now: Oak barrel, Brass lantern, Chandelier, Brass bell, Twin lantern A, Twin lantern B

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
//     +            "N": "AQAAAAAAAAA=",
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
//     -                    "Hash": "5e9fa99edac8dfb9b80404c7c7f5a54038c8fe5c",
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
//     +        "ModTime": "69",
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
//     +        "ModTime": "69",
//     +        "RefCount": "1"
//          },
//          "Value": {
//              "T": {
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50",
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
//     +            "Hash": "0ab6072e22db67c6618ed66e2ae92c6ae2e497a6",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "36d1df7d6d820124218ec2d157b3642ff82cc83b",
//     +                    "Hash": "9c8b9d48762bc8e365655ad5f275c09cb12b3a53",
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
//     +            "Hash": "3ee124219950c77c3e240f256ea8d9b3cd4a9777",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "a1d2ebcb710f3e0e7882a108a7abfb228e2038d5",
//     +                    "Hash": "116d0ef0d742cb54f7e24767b1cb1d7fc0cf4ce6",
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
//     +            "Hash": "1797ccd23a266db415650e5f7547a144519b47df",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "9bc85016a0075e1c0fd43050987b6e102d206117",
//     +                "Hash": "a9ea09bd6b9ff73057a90554b326750a06cd1ca1",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "f18ccd1196e2951f607de4cce480ca5a2a44ecdd",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](5)=
//     @@ -42,7 +42,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "8e40fcfbda00abea902b8b443fe287cab1a0cbf8",
//     +                    "Hash": "70d91c5b52830b3691608df4d0c289fda173f4f3",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41"
//                      },
//                      "Length": "1",
//     @@ -54,7 +54,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "LastObjectSize": "596",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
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
//     -            "Hash": "8f47b198cf3a7894ed01297d0fb62fb3dcef96bc",
//     +            "Hash": "8959e658144add39028239ad752a72e96bee62b9",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "81bd5ed400fe0052da7cad352580b937859a2edd",
//     +                    "Hash": "a7b3addc6be23db170c3e0a462aac6de117a79b3",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39"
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
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](-599)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-617)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](0)=
//     @@ -81,7 +81,7 @@
//                  }
//              },
//              {
//     -            "N": "AQAAAAAAAAA=",
//     +            "N": "AwAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58](-125)=
//     @@ -8,23 +8,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "ea9cd97e27dfbf8d25f58327c29cc2e6cb924b90",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "69",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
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
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "0ab6072e22db67c6618ed66e2ae92c6ae2e497a6",
//     +            "Hash": "2a14aa05aed23dba6a30022e2f462e8c3e1c9328",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](0)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "9c8b9d48762bc8e365655ad5f275c09cb12b3a53",
//     +                    "Hash": "33ed0a219553d1a67b177c33488f5da05bc21e16",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "3ee124219950c77c3e240f256ea8d9b3cd4a9777",
//     +            "Hash": "da11c4dbe2bdbea387df7bf187d5b17d7e05219f",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "116d0ef0d742cb54f7e24767b1cb1d7fc0cf4ce6",
//     +                    "Hash": "f117ae6aacb07a83e4f1fa8a10936c50b2eb3f74",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "1797ccd23a266db415650e5f7547a144519b47df",
//     +            "Hash": "6e02da97eaf14706e5fec7a19cc038af82dfb371",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "a9ea09bd6b9ff73057a90554b326750a06cd1ca1",
//     +                "Hash": "228223c431069969def9f7c12a7655925a0a2db0",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,7 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "f18ccd1196e2951f607de4cce480ca5a2a44ecdd",
//     +                "Hash": "56cfbc209e5e6ec6bd8ed30d6c32d189fe49d178",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "e9d713a4deecc87a8d71f7c888f9e7adaf507c9e",
//     +                    "Hash": "208076cb900449ed9fdf98cf86d253961372378d",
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
//     +            "Hash": "faa7c53f233827c2c88df8b6b70eb3e73b74cb8c",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](0)=
//     @@ -32,7 +32,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1403f91e9b6ba4a6ba507e8d17768d42152801b6",
//     +                    "Hash": "7f34106ccd9ef8ede551b5dc826a5bb79b65abab",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56"
//                      },
//                      "Index": "0",
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60](-603)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61](-617)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](-361)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-603)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-464)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]

// Error:
// that rope is gone: what held it has already fallen
