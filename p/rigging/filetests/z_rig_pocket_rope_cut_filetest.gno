// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(5, 0), 0)
}

func main(cur realm) {
	*rig.Slot(rigging.LevelShape(5, 0), 4) = nil
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:9](-128)=
//     @@ -21,23 +21,13 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:11"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "LastObjectSize": "577",
//     -        "ModTime": "0",
//     +        "ModTime": "16",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:11](5)=
//     @@ -12,7 +12,7 @@
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:11",
//              "IsEscaped": true,
//              "LastObjectSize": "246",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "16",
//     +        "RefCount": "1"
//          }
//      }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -34,7 +34,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "c1539ce3e14aff5f0d6510f8ef90564cbad24f52",
//     +                    "Hash": "b69521808c4932e4ff8a901248cf0bb5e420db15",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:9"
//                      },
//                      "Length": "2",
//     @@ -82,7 +82,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "941",
//     -        "ModTime": "0",
//     +        "ModTime": "16",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:7](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "LastObjectSize": "350",
//     -        "ModTime": "0",
//     +        "ModTime": "16",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "5e601d015151ae44b825cf2a6f2972311a1062e8",
//     +            "Hash": "cb035375cea40c0bba4a28d9e44f6d31e3d286d9",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:8"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:3](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "LastObjectSize": "400",
//     -        "ModTime": "6",
//     +        "ModTime": "16",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "d3bbdc02ae972c60c6d8e240aeba4b5e563b5290",
//     +                "Hash": "d439932150904b4c78d853ebb44961d792c8a034",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "f5738ed9b45a6a85fbe6e4636fdd67793ebdc971",
//     +                "Hash": "dd445bd2bf63cdc999c5672d256ab8219cf1d207",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
