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
	cutloose.Hang(cross(cur), me, 2)
	println(unreached(cutloose.Rig(me)), "|", cutloose.Rig(me)[:40])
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
//  | {"token":"g17pa40h7nmrz8egxeuaqchgjm407z

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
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
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57](579)={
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
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58"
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
//                     "Hash": "ac5e9e3e2d339f27bb9f0436e4e9dfe5d7aab2c2",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "LastObjectSize": "579",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60](378)={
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
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60",
//         "LastObjectSize": "378",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](747)={
//     "Fields": [
//         {
//             "N": "AgAAAAAAAAA=",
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
//                     "Hash": "f84db20c4f9dcfd93414d2e49773ff57bd04b11a",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57"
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
//                     "Hash": "fed5f65723fb98c4df2f4c2c0a2da23031d2c8ec",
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56",
//         "LastObjectSize": "747",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](353)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55",
//         "LastObjectSize": "353",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Rig"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "155ccd2ea9bfa5bd50b1974507136f886a19813e",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](733)={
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
//                     "Hash": "42ad7cfaad02a8d643fb3759fa182f947f345a2d",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55"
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54",
//         "LastObjectSize": "733",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](343)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53",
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
//             "Hash": "a181c4790db7c902103bff20640bcdef64d46687",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58](246)={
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
//         "IsEscaped": true,
//         "LastObjectSize": "246",
//         "ModTime": "0",
//         "RefCount": "2"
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
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,8 +12,8 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "5f1939e4ff60b45079e5a21f3472488ef29b8c99",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//     +                    "Hash": "7718165fba5bea57e33a797560d92f76a107048c",
//     +                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53"
//                      },
//                      "Index": "0",
//                      "TV": null
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "39",
//     +        "ModTime": "52",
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
//     +            "Hash": "73135c8d775c8bcc284f78fb7338c92d4c653c22",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "351b3d40c501242ec022b77585af32bdc6a6df54",
//     +                    "Hash": "0626569cd41393b85bfdacd7c7181f6811c6bffc",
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
//     +            "Hash": "071ee06912d7bd989b4f65f7e215c58fa11db634",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "3f93c1730cda52bd18859a4bfcfc2a905400dfb9",
//     +                    "Hash": "bedfe11f27c8231903bcb01baebff2898be42a89",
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
//     -        "ModTime": "52",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "a50d00fe7380c742df4e26e4363cdea5b8e306ec",
//     +            "Hash": "2fab95144f45124297e0995a865566c9644ce8dd",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:16"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14",
//              "LastObjectSize": "393",
//     -        "ModTime": "52",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "bd54ce7341750e9c19e514750da72a7cd28fa4f7",
//     +                "Hash": "803a60befe30a74b743a76d353ec3e858a31e15d",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:15"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -4,7 +4,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "IsEscaped": true,
//              "LastObjectSize": "6306",
//     -        "ModTime": "52",
//     +        "ModTime": "60",
//              "RefCount": "3"
//          },
//          "Parent": null,
//     @@ -123,6 +123,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "acb63d2ec7e29773bd9ac5499f73c4a3f76e1ebe",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:14"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "346",
//     -        "ModTime": "52",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "c917953eefd1bd21f89d8b431b3b891add794d86",
//     +            "Hash": "6f4800367d63dd8d3944e55473c143ecfffb128e",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "LastObjectSize": "391",
//     -        "ModTime": "52",
//     +        "ModTime": "60",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "5f68270963dd8030b0290d66a528a75199ab35de",
//     +                "Hash": "985194c4c95f2acff240b5c26b2ae6e97e6f08fa",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-747)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-245)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
