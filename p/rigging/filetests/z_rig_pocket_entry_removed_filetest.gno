// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(5, 0), 0)
	shape := rigging.LevelShape(5, 0)
	hold := shape.Ropes[5]
	rig.Find(hold.From).Holds[hold.Slot] = nil
}

func main(cur realm) {
	rig.Pocket.Remove("p06")
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:28](-125)=
//     @@ -7,23 +7,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/nt/avl/v0.Node"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "19cdfb19a51b3415a0bce3a919819d9e8c67a79b",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:29"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:28",
//              "LastObjectSize": "387",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:27",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:27](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:27",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "32",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "99f38106095627a45a00d83f459c3f9eff847298",
//     +            "Hash": "2f75c564e8a63c906acc8a04949a126e40bca41a",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:28"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -62,7 +62,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "98babc01cb4e941a11cd4f3f6865b014aed1e714",
//     +                    "Hash": "ce835d719c029f0ef10c69053001ef1126af3d47",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:27"
//                      },
//                      "Index": "0",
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
//     -            "Hash": "7bb8bf985042099332087201bdb06ab753205a22",
//     +            "Hash": "98fd020128f4142669e54d525c3596ecf039b506",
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
//     -                "Hash": "4220a9c354fa70e2d9910e29ff4293dfccfdeb66",
//     +                "Hash": "d75a07c3f818a771481789638a88e48fbaef587b",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "84cea19c332ff41e5ebe105837f28eaf77e5a1e5",
//     +                "Hash": "bd80a2565fcafbcfd5790e875765a3daf1308922",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
// d[0a93a145cde6085642b9867af6571289e2219a17:29](-344)
// d[0a93a145cde6085642b9867af6571289e2219a17:30](-698)
// d[0a93a145cde6085642b9867af6571289e2219a17:31](-355)
// d[0a93a145cde6085642b9867af6571289e2219a17:32](-460)
