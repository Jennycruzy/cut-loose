// PKGPATH: gno.land/r/test/player
package player

import (
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 1)
}

func main(cur realm) {
	me := cur.Address().String()
	_ = me
	cutloose.Cut(cross(cur), me, 0)
	cutloose.Reset(cross(cur), me)
}

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-128)=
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
//     -                    "Hash": "ee9bf56ae2ba4889966e3bf8828d52998704f511",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38"
//     -                },
//     -                "Length": "2",
//     -                "Maxcap": "2",
//     -                "Offset": "0"
//                  }
//              },
//              {
//     @@ -66,7 +56,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "LastObjectSize": "747",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "fd11d5558c7613e14969ed6a1ba80ea2ea4137e6",
//     +            "Hash": "a102707f0bbc3720ccd16c098bbdffa9feba4e74",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4e2819964a1fb8e5d09652f39d1f8440616560eb",
//     +                    "Hash": "8b86c19541ac0d6047c838d7aadb4899267a06d8",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "19db577045c32cacbc82c903bd6ae969fb8611f4",
//     +            "Hash": "269c587fc8aaa2267fb84d656d44a91aecd70e5d",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4bf2c99a5523f5e08b579a9ad6cefad4bb437a89",
//     +                    "Hash": "986eeb8c2b67f92090868e1a507ffd1d11fc855e",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "42",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "418de49af36198feb44748119ad133c384b9e934",
//     +            "Hash": "693ba5297d8b4fbc15f0162269ed0e6fd6a0245f",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "6fe87615a505c233f80fb616aaef4979bff2691c",
//     +                "Hash": "930be5e0c72563a500aeb649726248f4b5c11268",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "062d5a8b16188b3816c7907027884775226c29c2",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](-579)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](-378)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](-245)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-245)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](-130)=
//     @@ -7,16 +7,6 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/nt/avl/v0.Node"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "986eeb8c2b67f92090868e1a507ffd1d11fc855e",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "693ba5297d8b4fbc15f0162269ed0e6fd6a0245f",
//     +            "Hash": "327ba9b9f2656aed2a5b5f5ae05a9cc9944b3dff",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "930be5e0c72563a500aeb649726248f4b5c11268",
//     +                "Hash": "0d8ad48a29bd43091a2160b656056782fbe7d97f",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,7 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "062d5a8b16188b3816c7907027884775226c29c2",
//     +                "Hash": "6cd2b45c27ea421c95b3082782084896ad337fb4",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](-348)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](-738)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](-358)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-619)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-245)
// finalizerealm["gno.land/r/test/player"]

// Events:
// [
//   {
//     "type": "Hang",
//     "attrs": [
//       {
//         "key": "token",
//         "value": "g17pa40h7nmrz8egxeuaqchgjm407z05ug7unq4x"
//       },
//       {
//         "key": "level",
//         "value": "1"
//       },
//       {
//         "key": "height",
//         "value": "123"
//       }
//     ],
//     "pkg_path": "gno.land/r/cutloose/cutloose/v0"
//   },
//   {
//     "type": "Cut",
//     "attrs": [
//       {
//         "key": "token",
//         "value": "g17pa40h7nmrz8egxeuaqchgjm407z05ug7unq4x"
//       },
//       {
//         "key": "level",
//         "value": "1"
//       },
//       {
//         "key": "rope",
//         "value": "0"
//       },
//       {
//         "key": "height",
//         "value": "123"
//       }
//     ],
//     "pkg_path": "gno.land/r/cutloose/cutloose/v0"
//   },
//   {
//     "type": "Reset",
//     "attrs": [
//       {
//         "key": "token",
//         "value": "g17pa40h7nmrz8egxeuaqchgjm407z05ug7unq4x"
//       },
//       {
//         "key": "level",
//         "value": "1"
//       },
//       {
//         "key": "height",
//         "value": "123"
//       }
//     ],
//     "pkg_path": "gno.land/r/cutloose/cutloose/v0"
//   }
// ]
