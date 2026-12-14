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
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](5)=
//     @@ -30,7 +30,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "0377c96e0e7cf6cd19a4defe3d7972422c95ab3b",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38"
//                      },
//                      "Length": "2",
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
//     +        "ModTime": "56",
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
//     -                    "Hash": "dc85f792a9ff7d63dca5293a20b8709069697c27",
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
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d92f2624e60c32d82eef71722e8cfa2287ba77a1",
//     +            "Hash": "8c5518747b7bb02112a0ec2c7aacb068837b2f0a",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "d74f16ecba5f2eb1f32a4b5c3cbe459d31a48aa9",
//     +                    "Hash": "52b6d3c23716ef9bee8e82088da3b796182e7338",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d532326bbdb4587a5a2dd5af63de6487b06b28e1",
//     +            "Hash": "8f637c19eb94607ca2267abd328f29bbdc42e05b",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "41801a54d972d208458f30c3eacd55837e86a21e",
//     +                    "Hash": "b0b79d26f71bab3f91c659f8e87060a4b3ae0b23",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "021d4d30bb1c4308f07b6bc058d84639338322d2",
//     +            "Hash": "27038f813f2e525710396b1211ece050a2f88f10",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "c1e72f8f605eb413581ef53bb3c004b85f91451e",
//     +                "Hash": "28d8df63d1fc5acf5ce57169cb7a91f58f3d1d27",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "9822f1056c6f662433c7a01c248159272403162d",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](5)=
//     @@ -42,7 +42,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "e152d8a53d5b8562974cfc049e8bbbe571bbfe8d",
//     +                    "Hash": "e5062a30914ed8c78b7258e3864ac180c41c5464",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41"
//                      },
//                      "Length": "1",
//     @@ -54,7 +54,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "LastObjectSize": "596",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "ac4abdc00c82d747cbc7a5646445eabb1b1b4c9a",
//     +            "Hash": "cbd36ce6b46e76f14fe6ecce0cc5357d09a6d73c",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "2e1a2a08bed275a007fba1fc5391a070e6a84444",
//     +                    "Hash": "9fe88cae717be343d4e8c08670f71c4b07c79736",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39"
//                      },
//                      "Index": "0",
//     @@ -43,7 +43,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "LastObjectSize": "617",
//     -        "ModTime": "0",
//     +        "ModTime": "56",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "RefCount": "1"
//          }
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
//     -                    "Hash": "b0b79d26f71bab3f91c659f8e87060a4b3ae0b23",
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
//     -            "Hash": "27038f813f2e525710396b1211ece050a2f88f10",
//     +            "Hash": "296eb6a6e34b9d547bfed71bd1f3210ee808fb8d",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "28d8df63d1fc5acf5ce57169cb7a91f58f3d1d27",
//     +                "Hash": "ee5689ffe63e634ba5747f4f759993bc85af05cf",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,7 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "9822f1056c6f662433c7a01c248159272403162d",
//     +                "Hash": "8eb274b3c8dc6c984a4c9359f2d9ccfc83e699bb",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](-348)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](-738)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](-358)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-905)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](-622)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](-360)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](-601)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-272)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:53](-596)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:54](-397)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:55](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:56](-462)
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
