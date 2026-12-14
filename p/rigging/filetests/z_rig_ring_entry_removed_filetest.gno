// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(6, 0), 0)
	shape := rigging.LevelShape(6, 0)
	hold := shape.Ropes[8]
	rig.Find(hold.From).Holds[hold.Slot] = nil
}

func main(cur realm) {
	delete(rig.Ring, "keeper")
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:38](-287)=
//     @@ -1,43 +1,11 @@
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
//     -                        "@type": "/gno.PointerType",
//     -                        "Elt": {
//     -                            "@type": "/gno.RefType",
//     -                            "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -                        }
//     -                    },
//     -                    "V": {
//     -                        "@type": "/gno.PointerValue",
//     -                        "Base": {
//     -                            "@type": "/gno.RefValue",
//     -                            "Hash": "35725ee98d87662b05d53cc63459c8fcffaa7c15",
//     -                            "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:39"
//     -                        },
//     -                        "Index": "0",
//     -                        "TV": null
//     -                    }
//     -                }
//     -            }
//     -        ]
//     +        "List": []
//          },
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:38",
//              "LastObjectSize": "468",
//     -        "ModTime": "0",
//     +        "ModTime": "40",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -76,7 +76,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "124d6d6efd7e5224ba8791e1e5a1eefc714662b0",
//     +                "Hash": "ce5a2b0325ce04e0251fd58f225c6f07d6b6f5b6",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:38"
//                  }
//              },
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
//     -            "Hash": "8e26ab60af9af9d36883923df45107c2ebe50af6",
//     +            "Hash": "bb6aae9940085dd3f7f6e8317e8c889c6c731dfd",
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
//     -                "Hash": "997a94fdef00c9890053ccf96dd4b47de1e3f186",
//     +                "Hash": "8a3dd4060de9c49b7ea039251affacf1182e1b0a",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "eb72d334d8e764291ea6384da37e27949db581a8",
//     +                "Hash": "5a93c5d79bbfe71b608be7da03b8be9850ed9e0e",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
// d[0a93a145cde6085642b9867af6571289e2219a17:39](-355)
// d[0a93a145cde6085642b9867af6571289e2219a17:40](-460)
