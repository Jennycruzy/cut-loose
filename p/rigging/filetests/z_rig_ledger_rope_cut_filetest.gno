// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(4, 0), 0)
}

func main(cur realm) {
	shape := rigging.LevelShape(4, 0)
	hold := shape.Ropes[2]
	rig.Find(hold.From).Holds[hold.Slot] = nil
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:15](-125)=
//     @@ -27,22 +27,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:18"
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
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:14",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:18](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:18",
//              "IsEscaped": true,
//              "LastObjectSize": "356",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "20",
//     +        "RefCount": "1"
//          },
//          "Value": {
//              "T": {
// u[0a93a145cde6085642b9867af6571289e2219a17:14](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "84ae3668023ec6a5b83691a964d5a5943823a615",
//     +                    "Hash": "43dc9233adaa6fe25e6fdb31a04663f1e42bdf6a",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:15"
//                      },
//                      "Length": "2",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:14",
//              "LastObjectSize": "599",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:13](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "8694f18a6367d653c20cc60de079a11a1b3f0488",
//     +            "Hash": "a7719d8d3b5e9f928463426e8f2b6137f9cd86ec",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:14"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:12](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "f9262d83737a42e1053e7f221b96a9b726071af0",
//     +                    "Hash": "7cbdf7e86e2b57b1783c3fab9c32ff06967595db",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:13"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:11",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:11](5)=
//     @@ -42,7 +42,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "c537ff530d75900830140d7dc8008b9bafed66b9",
//     +                    "Hash": "1f9a73e45d5c878815a6099ca4bca6147ca5dda1",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:12"
//                      },
//                      "Length": "1",
//     @@ -54,7 +54,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:11",
//              "LastObjectSize": "599",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:10",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:10](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:10",
//              "LastObjectSize": "354",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "efde72f9334ed1130c28f042e1e3770be789df79",
//     +            "Hash": "c39ce9771fdca279b90423bad71844539f49b8da",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:11"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:9](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "6f8974c977d682dd8f8c5b506b5b80188be32522",
//     +                    "Hash": "e8cfff8b0a58a71ad66884c2c3a465f635b2f697",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:10"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "LastObjectSize": "395",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -29,7 +29,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "4e6a30ac59045510a2aa989bf828de7b6a499b80",
//     +                    "Hash": "7334416f1b38be2351e90c4563ce68fbccf7d44d",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:9"
//                      },
//                      "Length": "1",
//     @@ -102,7 +102,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "1030",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:7](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "LastObjectSize": "350",
//     -        "ModTime": "0",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "05a0a7309f7d0ad24c0ffbf17195c4171a8693fc",
//     +            "Hash": "d5695a30fc540d84c18bb98d030330064f91aa99",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:8"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:3](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "LastObjectSize": "400",
//     -        "ModTime": "6",
//     +        "ModTime": "20",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "e71f710e2c10ea333a70d0240c968fb90e613657",
//     +                "Hash": "b8678b854347737a3c21a791fc05405f127d1cc6",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "640b2f0fb0c01991e148a7dbbd6a4db7c8763e0e",
//     +                "Hash": "a5d175c86afab880ea2d4648e5c93077d20756b9",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
