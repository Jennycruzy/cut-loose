// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(6, 0), 0)
	*rig.Slot(rigging.LevelShape(6, 0), 8) = nil
}

func main(cur realm) {
	delete(rig.Ring(), "keeper")
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:15](-268)=
//     @@ -1,41 +1,11 @@
//      {
//          "List": {
//     -        "List": [
//     -            {
//     -                "Key": {
//     -                    "T": {
//     -                        "@type": "/gno.PrimitiveType",
//     -                        "value": "16"
//     -                    },
//     -                    "V": {
//     -                        "@type": "/gno.StringValue",
//     -                        "value": "keeper"
//     -                    }
//     -                },
//     -                "Value": {
//     -                    "T": {
//     -                        "@type": "/gno.RefType",
//     -                        "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -                    },
//     -                    "V": {
//     -                        "@type": "/gno.SliceValue",
//     -                        "Base": {
//     -                            "@type": "/gno.RefValue",
//     -                            "Hash": "559a76094e03def5cb93ce08e54efd34e84a39ce",
//     -                            "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:16"
//     -                        },
//     -                        "Length": "1",
//     -                        "Maxcap": "1",
//     -                        "Offset": "0"
//     -                    }
//     -                }
//     -            }
//     -        ]
//     +        "List": []
//          },
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:15",
//              "LastObjectSize": "449",
//     -        "ModTime": "0",
//     +        "ModTime": "16",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -73,7 +73,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "83341efcba0186da5172048830aaf72f8d7242e4",
//     +                "Hash": "2dca67d64dc2494c86d02f6111ce7949e42612be",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:15"
//                  }
//              }
//     @@ -81,7 +81,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "951",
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
//     -            "Hash": "adf6895a753a6f9b99526e61996c92c14d444303",
//     +            "Hash": "092460dc3a6b92492cb90789b233b6a2b6b414ad",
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
//     -                "Hash": "7c9f6078e37acb3af0c40e43188f23d36aaa4e55",
//     +                "Hash": "37685605c8222470f0e0fbc5945147dd6b2b978a",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "aceca83cfb9a5ca0e93f3e5a7ff5b6e942d9f197",
//     +                "Hash": "13744e5dd7d63a9c11e7a50ac9d9b2e5f9d4af8e",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
// d[0a93a145cde6085642b9867af6571289e2219a17:16](-245)
