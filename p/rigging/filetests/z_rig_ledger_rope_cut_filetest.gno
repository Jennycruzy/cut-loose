// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(4, 0), 0)
}

func main(cur realm) {
	*rig.Slot(rigging.LevelShape(4, 0), 2) = nil
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:9](-128)=
//     @@ -22,23 +22,13 @@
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
//     +        "ModTime": "12",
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
//     +        "ModTime": "12",
//     +        "RefCount": "1"
//          }
//      }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -34,7 +34,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "9d147a5e272b0ca5218d59f96049eceb7627cfab",
//     +                    "Hash": "d7ffaf235d583c84666e41af73f2e0bce4659a28",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:9"
//                      },
//                      "Length": "2",
//     @@ -73,7 +73,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "820",
//     -        "ModTime": "0",
//     +        "ModTime": "12",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:7](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "LastObjectSize": "350",
//     -        "ModTime": "0",
//     +        "ModTime": "12",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "c9fa2d273d64a53c50253dc451f343d60232c186",
//     +            "Hash": "dea15dc04b566d61b43b40b71ae7b3e0565d7ec2",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:8"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:3](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "LastObjectSize": "400",
//     -        "ModTime": "6",
//     +        "ModTime": "12",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "2d01cb95350bea3bcd6b8f16528cd746988dac9b",
//     +                "Hash": "7c9ed468f91c6e5c429c051472a9eaec64a49038",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "63e3912fb40001e6cc841555fe6586da9ece4b87",
//     +                "Hash": "d3cb8e44b4ecdac7a11463b49a502907fd8c5a50",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
