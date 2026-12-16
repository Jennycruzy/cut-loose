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
	cutloose.Hang(cross(cur), me, 1) // hang another level over the twins that were never cut
	println("hung level 1 over level 3")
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
// hung level 1 over level 3

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58](245)={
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//         "LastObjectSize": "245",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57](378)={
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
//                     "Hash": "856d723842f8f11556663a577f9699d39c9d7c2e",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "LastObjectSize": "378",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59](245)={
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59",
//         "LastObjectSize": "245",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](579)={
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
//                     "Hash": "1a9df08c77f2c61a88b4c2a939bdcb32725dd2c4",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57"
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
//                     "Hash": "4fb7ebbacfd43440ec2a7aafa05ad7d4d5cc6ca9",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "LastObjectSize": "579",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//         "RefCount": "1"
//     }
// }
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
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](747)={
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
//                     "Hash": "67242a5307a99216a97211785f7c909033ad116b",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56"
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
//                     "Hash": "86720ed3a9319cd1c6ac3b159264774a7c1eb602",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         },
//         {}
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//         "LastObjectSize": "747",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](353)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54",
//         "LastObjectSize": "353",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Rig"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "333e78106404b7c0af43be0d0d4d39ddef9c9582",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](733)={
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
//                     "Hash": "53dcb816b82d5f044192cbb35f31fe31ea512b74",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54"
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53",
//         "LastObjectSize": "733",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](343)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52",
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
//             "Hash": "d4ab247e00c413e064ce3d444f5cbd1c3e2a124d",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53"
//         }
//     }
// }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](5)=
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
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//              "LastObjectSize": "255",
//     -        "ModTime": "0",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,8 +12,8 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1756080fee3ccb161298cf02daf4b35a8eb56e7a",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//     +                    "Hash": "00ed5d448f6eba745dd64830759875db48e7ce60",
//     +                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52"
//                      },
//                      "Index": "0",
//                      "TV": null
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "39",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "LastObjectSize": "359",
//     -        "ModTime": "0",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "0aae990742deb8d3dbb3fa999ff51c53aa2ac550",
//     +            "Hash": "7023cbe1cddb04318511bd40907e8b563ebb1715",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "351b3d40c501242ec022b77585af32bdc6a6df54",
//     +                    "Hash": "41e022867bc012030a5d4eedb509d8405d749ee0",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41",
//              "LastObjectSize": "739",
//     -        "ModTime": "0",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "LastObjectSize": "344",
//     -        "ModTime": "0",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "248c1de4e9bfec3881815b89d299e0db29b77c1c",
//     +            "Hash": "c61f44bc5cddfae2e4fc613e361db9257609750e",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "3f93c1730cda52bd18859a4bfcfc2a905400dfb9",
//     +                    "Hash": "75e06a78b56b759a1bd84a90e027652f985d6e0f",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16",
//              "LastObjectSize": "392",
//     -        "ModTime": "39",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15",
//              "LastObjectSize": "349",
//     -        "ModTime": "51",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "a50d00fe7380c742df4e26e4363cdea5b8e306ec",
//     +            "Hash": "dfba8b7366c712a056cb0b51c027b302d90ab6eb",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14",
//              "LastObjectSize": "393",
//     -        "ModTime": "51",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "29464d21267b7b6d4e79b992112da29ffd2a1111",
//     +                "Hash": "b04e826af4ff0a264ef4b0260b5ed68ab12b7267",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -4,7 +4,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "IsEscaped": true,
//              "LastObjectSize": "6306",
//     -        "ModTime": "51",
//     +        "ModTime": "60",
//              "RefCount": "3"
//          },
//          "Parent": null,
//     @@ -123,6 +123,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "133818e1c034c9793843b13454a50f30894a0327",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "346",
//     -        "ModTime": "51",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "bd95d50377d772dbaf7c0e8393454b3eb655c31e",
//     +            "Hash": "fd83a7812a6cea14142605cd24a192023a9dcd5d",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "LastObjectSize": "391",
//     -        "ModTime": "51",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "eec56560e77ec3877633f9a222d53aa29c845b37",
//     +                "Hash": "a9a5d961493b39a2952a99ef022dd0e57b75fe14",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-379)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-614)
// finalizerealm["gno.land/r/test/player"]
