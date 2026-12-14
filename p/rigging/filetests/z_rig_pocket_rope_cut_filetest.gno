// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(5, 0), 0)
}

func main(cur realm) {
	shape := rigging.LevelShape(5, 0)
	hold := shape.Ropes[5]
	rig.Find(hold.From).Holds[hold.Slot] = nil
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:15](-125)=
//     @@ -26,22 +26,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:21"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:15",
//              "LastObjectSize": "617",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:14",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:21](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:21",
//              "IsEscaped": true,
//              "LastObjectSize": "356",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "32",
//     +        "RefCount": "1"
//          },
//          "Value": {
//              "T": {
// u[0a93a145cde6085642b9867af6571289e2219a17:14](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1df378cbb84a58414069cb157f2725f02e3423df",
//     +                    "Hash": "6c437c7c991848a25938c1deed909b2a443b485d",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:15"
//                      },
//                      "Length": "2",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:14",
//              "LastObjectSize": "599",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:13](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "173792b2af5ed4e3533e31457ba4271c3dea791c",
//     +            "Hash": "a1843613aa9861385d3339ee3e9b1536614b7239",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:14"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:12](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "2ac1711d69db6b69a928fa891c487a3f74b5d914",
//     +                    "Hash": "0308bfd2cbef1487fbff4471edcc4c48cf9873b5",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:13"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:11",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:11](5)=
//     @@ -42,7 +42,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "b2711e1cd4ad4f0066431d6822941248a6430120",
//     +                    "Hash": "8476d86a795194b3b2018ae15eb61c216d08b914",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:12"
//                      },
//                      "Length": "1",
//     @@ -54,7 +54,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:11",
//              "LastObjectSize": "596",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:10",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:10](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:10",
//              "LastObjectSize": "354",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "a7611602c9f3c93aaf777cdd7270a4c600b68edf",
//     +            "Hash": "4132a790fc37bbf18744446477b303d75c68de6f",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:11"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:9](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "0062e8b5054912ec7e5c1f5c3d399edd26aa6276",
//     +                    "Hash": "999954d838dcc113c4947918a8b1a3cddfcc3d80",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:10"
//                      },
//                      "Index": "0",
//     @@ -43,7 +43,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "LastObjectSize": "615",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -29,7 +29,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "b05d769434d33c43be5019fa0b3bbc03f0d97710",
//     +                    "Hash": "79b428f4effc8377d773708b46b2f9337a52c770",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:9"
//                      },
//                      "Length": "2",
//     @@ -101,7 +101,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "1027",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:7](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "LastObjectSize": "350",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "7b0d92d521e7fcef1c3547ece96103889692fe5c",
//     +            "Hash": "cd8c81bbdfbe35aab3e17003bd5e12e4f8401c48",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:8"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:3](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "LastObjectSize": "400",
//     -        "ModTime": "6",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "6cb9eb69e840e5375b97b0f09dea43fceb06c847",
//     +                "Hash": "c30d65dc997390520fe0994b04d8ad09ee967e80",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "5b44c3ddc17d38fe180c122f76b2e43edd72a784",
//     +                "Hash": "4f5700fdfb71dbdd947faaef3262c6e00df4e5b0",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
