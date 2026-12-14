// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(6, 0), 0)
}

func main(cur realm) {
	shape := rigging.LevelShape(6, 0)
	hold := shape.Ropes[8]
	rig.Find(hold.From).Holds[hold.Slot] = nil
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:32](-125)=
//     @@ -26,22 +26,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:33"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:32",
//              "LastObjectSize": "617",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:31",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:33](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:33",
//              "IsEscaped": true,
//              "LastObjectSize": "356",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "40",
//     +        "RefCount": "1"
//          },
//          "Value": {
//              "T": {
// u[0a93a145cde6085642b9867af6571289e2219a17:31](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "b9ec48b83706ecfbce6082f4b790b58fcf0a2799",
//     +                    "Hash": "fd304e32fe95183350063092189fefad4d76ec22",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:32"
//                      },
//                      "Length": "2",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:31",
//              "LastObjectSize": "603",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:30",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:30](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:30",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:29",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "ccda1b0df41f1cec8746aa984bc09085eb9feb4b",
//     +            "Hash": "c37ad08f370abc293b1419e3f47c1067da4ca1f1",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:31"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:29](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "2cc9756132f6fb056623554b51d6e8bc62bcbe9d",
//     +                    "Hash": "2f0e10a9408aaad1086727bfc5be19f9f69280fa",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:30"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:29",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:28",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:28](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "64694aff8aaf44bf2509fb27f4eac40366e452ad",
//     +                    "Hash": "49537651b2670462b3942b9157ec85b728d20a98",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:29"
//                      },
//                      "Length": "1",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:28",
//              "LastObjectSize": "598",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:27",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:27](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:27",
//              "LastObjectSize": "354",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "fca0c4e4ee34e5d978429b6ea4ecba6f9ca5fc04",
//     +            "Hash": "3509962315d0459f49c50f46b625945594f1ad12",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:28"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:9](5)=
//     @@ -32,7 +32,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "94fcb3280e76637ea5ca17c005f0fafce11d9998",
//     +                    "Hash": "7fb5c0a1ac8be27872fa81aba03adc845bd57d1f",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:27"
//                      },
//                      "Index": "0",
//     @@ -62,7 +62,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "LastObjectSize": "835",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -29,7 +29,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "92e1d5dc15d836774e9ebe5764f7be8698db10f1",
//     +                    "Hash": "b59b5ff6494c2767c83ef92bc2e30515ccba8642",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:9"
//                      },
//                      "Length": "3",
//     @@ -96,7 +96,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "1003",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:7](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "LastObjectSize": "350",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "c0438014dcdb4e07b958a7609032bd7b58d894c0",
//     +            "Hash": "8e1a413c0ea3069f2def544831fab6eeb68d6558",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:8"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:3](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "LastObjectSize": "400",
//     -        "ModTime": "6",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "54238c9073c2c781fbdb525dccfd9116de3ab1bf",
//     +                "Hash": "91b253626ec656d7a92a57deaf3b93bf9add19f3",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "daed89cf620f89f9b30f4b0f1f44e396c7883a74",
//     +                "Hash": "724b10a8a320b6c9c70abcb83b866cdef59969f0",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
