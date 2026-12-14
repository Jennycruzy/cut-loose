// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(5, 0), 0)
	*rig.Slot(rigging.LevelShape(5, 0), 4) = nil
}

func main(cur realm) {
	rig.Pocket().Remove("p05")
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:13](-125)=
//     @@ -7,23 +7,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/nt/avl/v0.Node"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "f29cf7b79e67831f68a3da368e46db5ae1a9f63e",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:14"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "LastObjectSize": "387",
//     -        "ModTime": "0",
//     +        "ModTime": "16",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:12](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "16",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "57997ab56a1b3aaadf5c533c8b1bd7976f241cbe",
//     +            "Hash": "a0f27af403658f4460587c86a32acdcc6b25b80d",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:13"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -71,7 +71,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "0c85e854fff4809092805c1e9d276a2e7e2f330e",
//     +                    "Hash": "a55cda76a0f82abf592d3c38cddeeb9db5c8ee29",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:12"
//                      },
//                      "Index": "0",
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
//     -            "Hash": "cc2e2a897873bc367e6e9f4dcd5195d5c5fd78b6",
//     +            "Hash": "711e1d2787fa314c0ee4799c3c57dfc1be7beaca",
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
//     -                "Hash": "57ca4a8141d9e91a550d5292fdc886315410e9ff",
//     +                "Hash": "19e64f9b790f037ecf43c538d3837da99afb0edc",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "e145704a23d0eafc81d8b6eac3ec31718da91855",
//     +                "Hash": "ad8b961bafb7a61f8f7c6977385e79c8cdc0c09c",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
// d[0a93a145cde6085642b9867af6571289e2219a17:14](-344)
// d[0a93a145cde6085642b9867af6571289e2219a17:15](-679)
// d[0a93a145cde6085642b9867af6571289e2219a17:16](-245)
