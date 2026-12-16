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
// cut rope 0; not reached now: Oak barrel, Tin lantern, Copper lantern
// cut rope 1; not reached now: Oak barrel, Brass lantern, Chandelier, Small bell, Tin lantern, Copper lantern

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
//     -                    "Hash": "63e9acb6c18634545ae34f667c7eafcdaa7dbf78",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50"
//     -                },
//     -                "Length": "2",
//     -                "Maxcap": "2",
//     -                "Offset": "0"
//                  }
//              },
//              {
//     @@ -83,7 +73,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "LastObjectSize": "954",
//     -        "ModTime": "0",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:8](5)=
//     @@ -2,11 +2,12 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:8",
//              "LastObjectSize": "216",
//     -        "ModTime": "0",
//     +        "ModTime": "57",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//          "Value": {
//     +        "N": "AQAAAAAAAAA=",
//              "T": {
//                  "@type": "/gno.PrimitiveType",
//                  "value": "32"
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](5)=
//     @@ -23,7 +23,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51",
//              "IsEscaped": true,
//              "LastObjectSize": "379",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "57",
//     +        "RefCount": "1"
//          }
//      }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](5)=
//     @@ -23,7 +23,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53",
//              "IsEscaped": true,
//              "LastObjectSize": "379",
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
//     +            "Hash": "59c4a29251c8922136545bf5df5cda83c2e1cfe5",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "186accc1eaa140a67b373298b6549a801c81fad6",
//     +                    "Hash": "e16eb853a4eeaa5bdc83d69e46a35780e6ff3c5e",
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
//     +            "Hash": "c10f5f1caa57d8ded851a3ba42bc366fc4022939",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "2a9433eb85f7622acfbf9df66a55fa2451d4d5f1",
//     +                    "Hash": "6722ef6247e394d5bef5ba351c7f7195d1c46dd4",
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
//     +            "Hash": "518420646cf25edd3a30142320c6ffa1718717f1",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "e76508b3bd12bd43e7623a0ccd596a6329504df9",
//     +                "Hash": "46399d0e41ffac8bc433f8a3cbf1bc19639915be",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "50cbd799cfa2287f3554fd60a3da6e3413ba27d0",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
//     @@ -63,7 +64,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "1846500da2485211f8bb2e7c61edaf8378828c40",
//     +                "Hash": "e2fe6b7bce031a04d0cf86f6600d70a3c1878048",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:8"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-579)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-133)=
//     @@ -22,7 +22,7 @@
//                  }
//              },
//              {
//     -            "N": "AQAAAAAAAAA=",
//     +            "N": "AwAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -38,17 +38,6 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "340d10beaf12deeb1e54e9a5fd8ebd7eb3ba3db3",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55"
//     -                },
//     -                "Length": "2",
//     -                "Maxcap": "2",
//     -                "Offset": "0"
//                  }
//              },
//              {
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
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "59c4a29251c8922136545bf5df5cda83c2e1cfe5",
//     +            "Hash": "264ab9ff4217d3c82b55ca057e751281371625e6",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](0)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "e16eb853a4eeaa5bdc83d69e46a35780e6ff3c5e",
//     +                    "Hash": "54a2586b0fb3e86fb37c4e1b171bfecafdb149e4",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "c10f5f1caa57d8ded851a3ba42bc366fc4022939",
//     +            "Hash": "05ddc0a16a0112b089b847befbc4b2f069be4351",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "6722ef6247e394d5bef5ba351c7f7195d1c46dd4",
//     +                    "Hash": "29025d20e277568b504057c70973a1beadff5716",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "518420646cf25edd3a30142320c6ffa1718717f1",
//     +            "Hash": "aa55eddb0e9394b6cb32133c9edf28661968ba1f",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "46399d0e41ffac8bc433f8a3cbf1bc19639915be",
//     +                "Hash": "88d0fb94338970f12498bfc0d2a68939603a5c2a",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,7 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "50cbd799cfa2287f3554fd60a3da6e3413ba27d0",
//     +                "Hash": "c080fc1cba51a4fc4c293c3de99524b89381b0cb",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-384)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-245)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]

// Error:
// nothing reaches that rope from the rafters any more, so cutting it changes nothing
