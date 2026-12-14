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
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:71](468)={
//     "Fields": [
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "barrel"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "Spare barrel"
//             }
//         },
//         {
//             "N": "BQAAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:71",
//         "LastObjectSize": "468",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:70",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:70](355)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:70",
//         "LastObjectSize": "355",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:67",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "65543102367c0ae42b0804d0a24dad3abd30d1a6",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:71"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:67](617)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:68"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "13a48e11cb5fb17db6f5642650dca87239fe8076",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:70"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:67",
//         "LastObjectSize": "617",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:66",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:66](602)={
//     "Fields": [
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "lantern"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "Left lantern"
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
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "8126b4653dab728b3cdc837bff4baf42519acaf6",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:67"
//                 },
//                 "Length": "2",
//                 "Maxcap": "2",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:66",
//         "LastObjectSize": "602",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:65",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:65](355)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:65",
//         "LastObjectSize": "355",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:64",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "056f651b6940206420202f845e5f985581a7372f",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:66"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:64](397)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "c61131916dc4dea4f0bb0217ed36480a94a5e093",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:65"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:64",
//         "LastObjectSize": "397",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:63",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:63](596)={
//     "Fields": [
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "hook"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "Left hook"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "acdc2a2d920ed5ca9e7fa390310bd27b812b0595",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:64"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:63",
//         "LastObjectSize": "596",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62](355)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62",
//         "LastObjectSize": "355",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "7b764c891833ab57c6d7656b93b48cccc40680f6",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:63"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:77](397)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:68"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:77",
//         "LastObjectSize": "397",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:76",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:76](603)={
//     "Fields": [
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "lantern"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "Right lantern"
//             }
//         },
//         {
//             "N": "AwAAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "b3f56c0faa9d5766e4186f65e4c0fee64d34367b",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:77"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:76",
//         "LastObjectSize": "603",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:75",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:75](355)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:75",
//         "LastObjectSize": "355",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:74",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "ce9b27642a3c2d92f96d626e889a08fea3d21194",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:76"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:74](397)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "6fb5dd73e6633f15117b1b3247e79432d6ed5305",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:75"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:74",
//         "LastObjectSize": "397",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:73",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:73](597)={
//     "Fields": [
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "hook"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "Right hook"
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
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "9c89d27ebe8cabc6904975349abd0d9efcbd695c",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:74"
//                 },
//                 "Length": "1",
//                 "Maxcap": "1",
//                 "Offset": "0"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:73",
//         "LastObjectSize": "597",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:72",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:72](355)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:72",
//         "LastObjectSize": "355",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "9ae092f561247db27cbb48ece820c5b23c72ccf6",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:73"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61](617)={
//     "Data": null,
//     "List": [
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "00e2c14243799aa73d0ca1ddfcefb7d91828fc50",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:62"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                 }
//             },
//             "V": {
//                 "@type": "/gno.PointerValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "fbab591a8c453e69aba1d4a2216bc3c5e2c7714e",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:72"
//                 },
//                 "Index": "0",
//                 "TV": null
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61",
//         "LastObjectSize": "617",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60](900)={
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
//             "T": {
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             },
//             "V": {
//                 "@type": "/gno.SliceValue",
//                 "Base": {
//                     "@type": "/gno.RefValue",
//                     "Hash": "171dc507d7ff2ca9bf17923b574e212c192ea2d1",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:61"
//                 },
//                 "Length": "2",
//                 "Maxcap": "2",
//                 "Offset": "0"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PointerType",
//                 "Elt": {
//                     "@type": "/gno.RefType",
//                     "ID": "gno.land/p/nt/avl/v0.Tree"
//                 }
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.MapType",
//                 "Key": {
//                     "@type": "/gno.PrimitiveType",
//                     "value": "16"
//                 },
//                 "Value": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 }
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "65536"
//             }
//         },
//         {
//             "N": "AgAAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60",
//         "LastObjectSize": "900",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59](353)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59",
//         "LastObjectSize": "353",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//         "RefCount": "1"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Rig"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "6182aa3b7b4cf8ff732024f725f0100941c1ff70",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:60"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58](733)={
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
//                     "Hash": "b6d8faa3835ab598ad73b3d2a7e2db50f1f7d26e",
//                     "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:59"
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
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58",
//         "LastObjectSize": "733",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57](343)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57",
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
//             "Hash": "a2fd12e3e10d74c2d86a4509c99dc7c8ae31f5c4",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:58"
//         }
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:69](470)={
//     "Fields": [
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "chandelier"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "16"
//             },
//             "V": {
//                 "@type": "/gno.StringValue",
//                 "value": "Chandelier"
//             }
//         },
//         {
//             "N": "BAAAAAAAAAA=",
//             "T": {
//                 "@type": "/gno.PrimitiveType",
//                 "value": "32"
//             }
//         },
//         {
//             "T": {
//                 "@type": "/gno.SliceType",
//                 "Elt": {
//                     "@type": "/gno.PointerType",
//                     "Elt": {
//                         "@type": "/gno.RefType",
//                         "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                     }
//                 },
//                 "Vrd": false
//             }
//         }
//     ],
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:69",
//         "LastObjectSize": "470",
//         "ModTime": "0",
//         "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:68",
//         "RefCount": "1"
//     }
// }
// c[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:68](356)={
//     "ObjectInfo": {
//         "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:68",
//         "IsEscaped": true,
//         "LastObjectSize": "356",
//         "ModTime": "0",
//         "RefCount": "2"
//     },
//     "Value": {
//         "T": {
//             "@type": "/gno.RefType",
//             "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//         },
//         "V": {
//             "@type": "/gno.RefValue",
//             "Hash": "47974b3e732245f957a049dae48f2a6e3c691f8d",
//             "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:69"
//         }
//     }
// }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:11](0)=
//     @@ -2,12 +2,12 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:11",
//              "LastObjectSize": "222",
//     -        "ModTime": "33",
//     +        "ModTime": "56",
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
//     -                    "Hash": "41801a54d972d208458f30c3eacd55837e86a21e",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//     +                    "Hash": "98ff7dfeaf05c00a1028bd27f187d3abd69e1f3e",
//     +                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:57"
//                      },
//                      "Index": "0",
//                      "TV": null
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -4,7 +4,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "IsEscaped": true,
//              "LastObjectSize": "5440",
//     -        "ModTime": "56",
//     +        "ModTime": "77",
//              "RefCount": "3"
//          },
//          "Parent": null,
//     @@ -93,7 +93,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "b2187eb4a90daebef2c79a43c18fa311d3a06024",
//     +                "Hash": "87c481efcee9e76d5e59a5e3dd2cc6c3d4afd7e6",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:11"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "LastObjectSize": "346",
//     -        "ModTime": "56",
//     +        "ModTime": "77",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "021d4d30bb1c4308f07b6bc058d84639338322d2",
//     +            "Hash": "251e2465d77afb411a53804275a6f8278f2e48d4",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4",
//              "LastObjectSize": "391",
//     -        "ModTime": "56",
//     +        "ModTime": "77",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "c1e72f8f605eb413581ef53bb3c004b85f91451e",
//     +                "Hash": "8790abb2992ff75cac23fbc388dada4222c61d5e",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](-343)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](-733)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](-353)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-900)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](-617)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](-596)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](-603)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-617)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](-599)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-460)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-468)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](-596)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](-462)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
