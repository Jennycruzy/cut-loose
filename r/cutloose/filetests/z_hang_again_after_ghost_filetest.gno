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
	cutloose.Cut(cross(cur), me, 1)
	println("cut rope 1; not reached now:", unreached(cutloose.Rig(me)))
	cutloose.Hang(cross(cur), me, 1)
	println("hung level 1 over a rig with a ghost pair")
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
// cut rope 1; not reached now: Twin lantern A, Twin lantern B
// hung level 1 over a rig with a ghost pair

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](5)=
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
//     -                    "Hash": "3a6fb710d7a13d47ec5740168453d6c52ce01f72",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50"
//                      },
//                      "Length": "2",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "LastObjectSize": "614",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-128)=
//     @@ -5,16 +5,6 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              },
//              {
//     @@ -38,7 +28,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50",
//              "LastObjectSize": "579",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](5)=
//     @@ -23,7 +23,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51",
//              "IsEscaped": true,
//              "LastObjectSize": "379",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "53",
//     +        "RefCount": "1"
//          }
//      }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:8](5)=
//     @@ -2,11 +2,12 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:8",
//              "LastObjectSize": "216",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//          "Value": {
//     +        "N": "AQAAAAAAAAA=",
//              "T": {
//                  "@type": "/gno.PrimitiveType",
//                  "value": "32"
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
//     -            "Hash": "bf0e0a5ce4aabad074210108f3e9b5815b4f810b",
//     +            "Hash": "648e7b20654f8f5acf701694bac4af3933d989c0",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "80da766fbbe819d7d7ebddf7c298d3e5eee6a5c7",
//     +                    "Hash": "1509b03dccdfd31816815820839c59bacbee9b2f",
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
//     -            "Hash": "a40be67b3bfe929dfefa81acd205223f9d38d71a",
//     +            "Hash": "db8853dd7edcfbb33e15b4e74aa329704e6f66af",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "5540e2116ab5e44d247f2de5f45322d35b4e0410",
//     +                    "Hash": "5cf893fa21e678fde12941d91a2ffcfb32f578eb",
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
//     -            "Hash": "57a6c6da87c02eb7fa9af07d7d2837403515d7ea",
//     +            "Hash": "7dba4f5775d5b7050923e7ddaba86b709fbca352",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "ca0a7c82c391d2f57872c761774e3eea2fca2ccc",
//     +                "Hash": "2fd7be2c3b48497c1bdef2af403a12538b01d226",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "0a220a4330bb559e0a41f590423d1fcf1865747b",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
//     @@ -63,7 +64,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "1846500da2485211f8bb2e7c61edaf8378828c40",
//     +                "Hash": "71786e124f2d739f82dd8135543255349351046c",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:8"
//                  }
//              },
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60](245)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60",
//         "LastObjectSize": "245",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59](378)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "35f330e1af8e7f3af0fbd5c6b4818a802d09480a",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59",
//         "LastObjectSize": "378",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61](245)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61",
//         "LastObjectSize": "245",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58](579)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "afcc3871a5e82fd94c4fe56bd7d2efb8c12861cc",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "76fa92748265c3308f60f17a0c37c715bdad3ea2",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//         "LastObjectSize": "579",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62](245)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62",
//         "LastObjectSize": "245",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57](747)={
//     "Fields": [
//         {
//             "N": "AQAAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         },
//         {
//             "N": "0DcAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "1024"
//             }
//         },
//         {
//             "N": "AQAAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "65536"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "3b6d10da679e5bc86fdec38a9b11462f7de8a421",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58"
//                 },
//                 "Length": "2",
//                 "Maxcap": "2",
//                 "Offset": "0"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.RefType",
//                 "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "4ecc83186fcd936b4f778e0c99086fc5db8c8b5d",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         },
//         {}
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "LastObjectSize": "747",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](353)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "LastObjectSize": "353",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Rig"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "473c01be7e3c4ebb2d0a547bf179e39f37f04df1",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](733)={
//     "Fields": [
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "g17pa40h7nmrz8egxeuaqchgjm407z05ug7unq4x"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Rig"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "7cd933944c4ab6b62db06c093ed1bf10d0152499",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "64"
//             }
//         },
//         {
//             "N": "AQAAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/nt/avl/v0.Node"
//                 }
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/nt/avl/v0.Node"
//                 }
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//         "LastObjectSize": "733",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](343)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54",
//         "LastObjectSize": "343",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/nt/avl/v0.Node"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "516f67eedaffbe4104ac5e905af45c2d58c7ab6b",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55"
//         }
//     }
// }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](5)=
//     @@ -8,7 +8,7 @@
//                  }
//              },
//              {
//     -            "N": "AQAAAAAAAAA=",
//     +            "N": "AgAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "32"
//     @@ -18,7 +18,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//              "LastObjectSize": "255",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,8 +12,8 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "5cf893fa21e678fde12941d91a2ffcfb32f578eb",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//     +                    "Hash": "afbce28e61c06b81dae99ee5c3bb162e2eb3688d",
//     +                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54"
//                      },
//                      "Index": "0",
//                      "TV": null
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "LastObjectSize": "359",
//     -        "ModTime": "0",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "69c764f05d51efe5efcd90c025671daeadc44137",
//     +            "Hash": "523c8be21d36cb322673cee74bf1c6783215bee0",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "594209d0dcd5e31845d06e5cbe3efbd976a2a251",
//     +                    "Hash": "38d3c7c9ae1bfa1323e1ee13eb62a2dd2ca8c49e",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//              "LastObjectSize": "739",
//     -        "ModTime": "0",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "LastObjectSize": "344",
//     -        "ModTime": "0",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:17",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "89ce6cf0173f93ae6d3aca68d0b2c2a5dcb1104c",
//     +            "Hash": "609ea3d70183299edf6d750c96cbe5738408b946",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:17](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "fb44bfdc94cd16e6264dd5bd9497430f1e0a756d",
//     +                    "Hash": "41c0460ce0ef9508ebc0381e89405a24d741dcd1",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:17",
//              "LastObjectSize": "392",
//     -        "ModTime": "41",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16",
//              "LastObjectSize": "349",
//     -        "ModTime": "53",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "69e46cd384c81d291c11df79c7a70dbd390862af",
//     +            "Hash": "8d58829d68b1d967510386793c1ad12cf53a8eb5",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:17"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15",
//              "LastObjectSize": "393",
//     -        "ModTime": "53",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "ff4307b90e8050c44184cc1cf1c0647aadec5b1b",
//     +                "Hash": "c6e5e5c89ae6fa64f653a2db1c9ae6d410f2cea1",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -4,7 +4,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "IsEscaped": true,
//              "LastObjectSize": "6620",
//     -        "ModTime": "53",
//     +        "ModTime": "62",
//              "RefCount": "3"
//          },
//          "Parent": null,
//     @@ -54,7 +54,6 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "0a220a4330bb559e0a41f590423d1fcf1865747b",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
//     @@ -134,6 +133,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "736a84fa8682ca0ad7a17ce67a648de4f31fe943",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "346",
//     -        "ModTime": "53",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "7dba4f5775d5b7050923e7ddaba86b709fbca352",
//     +            "Hash": "339d108cfc94d3b5d7073ad14faf8a0871700381",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "LastObjectSize": "391",
//     -        "ModTime": "53",
//     +        "ModTime": "62",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "2fd7be2c3b48497c1bdef2af403a12538b01d226",
//     +                "Hash": "b1b0f412ff94de6846367c45489eaff78b2d5267",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-451)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-348)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-738)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-358)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-619)
// finalizerealm["gno.land/r/test/player"]
