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
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](245)={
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//         "LastObjectSize": "245",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](579)={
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
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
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
//                     "Hash": "dec43de4372d85c1ec9085294a2535b688f3d371",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//         "LastObjectSize": "579",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](378)={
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
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50",
//         "LastObjectSize": "378",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](747)={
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
//             "N": "AgAAAAAAAAA=",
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
//                     "Hash": "a3293ea52505806bd1b39cf801221cd9371d4b38",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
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
//                     "Hash": "32be59d5f398586a2ead6bf57d4c45eb6076947b",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         },
//         {}
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//         "LastObjectSize": "747",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](353)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//         "LastObjectSize": "353",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Rig"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "8c68777905997519751002f2b8c12436fb03bcac",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](733)={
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
//                     "Hash": "60052a53a98e0b580e97363e824c910c8b8f8e13",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45"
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//         "LastObjectSize": "733",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](343)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//         "LastObjectSize": "343",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/nt/avl/v0.Node"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "ef6a27df4ab519d0f8c57914580a0770e980a5c1",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](246)={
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//         "IsEscaped": true,
//         "LastObjectSize": "246",
//         "ModTime": "0",
//         "RefCount": "2"
//     }
// }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:11](0)=
//     @@ -2,12 +2,12 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:11",
//              "LastObjectSize": "222",
//     -        "ModTime": "33",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//          "Value": {
//     -        "N": "AQAAAAAAAAA=",
//     +        "N": "AgAAAAAAAAA=",
//              "T": {
//                  "@type": "/gno.PrimitiveType",
//                  "value": "32"
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,8 +12,8 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4bf2c99a5523f5e08b579a9ad6cefad4bb437a89",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//     +                    "Hash": "360f3df2a14caaf768211e98d7bcad6443689731",
//     +                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43"
//                      },
//                      "Index": "0",
//                      "TV": null
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -4,7 +4,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "IsEscaped": true,
//              "LastObjectSize": "5440",
//     -        "ModTime": "42",
//     +        "ModTime": "50",
//              "RefCount": "3"
//          },
//          "Parent": null,
//     @@ -93,7 +93,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "b2187eb4a90daebef2c79a43c18fa311d3a06024",
//     +                "Hash": "345e50f52b6642d2efa6098948aecf72829b0351",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:11"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "LastObjectSize": "346",
//     -        "ModTime": "42",
//     +        "ModTime": "50",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "418de49af36198feb44748119ad133c384b9e934",
//     +            "Hash": "08cd3f0a1f6c2be940413f0408f1dec1f57dd2a6",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4",
//              "LastObjectSize": "391",
//     -        "ModTime": "42",
//     +        "ModTime": "50",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "6fe87615a505c233f80fb616aaef4979bff2691c",
//     +                "Hash": "b96872b8b0a6570e106e551cd54fa3e65ba143fc",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-747)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-245)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
