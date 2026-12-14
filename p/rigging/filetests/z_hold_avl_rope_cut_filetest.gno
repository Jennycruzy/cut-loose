// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/nt/avl/v0"

type Thing struct {
	Name  string
	Holds []*Thing
}

var (
	hook  *Thing
	tree  = avl.NewTree()
	table = map[string]*Thing{}
	shelf []*Thing
)

func init() {
	x := &Thing{Name: "x"}
	hook = &Thing{Name: "hook", Holds: []*Thing{x}}
	tree.Set("k", x)
}

func main(cur realm) {
	hook.Holds[0] = nil
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:15](-125)=
//     @@ -8,22 +8,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/r/test/holds.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:16"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:15",
//              "LastObjectSize": "388",
//     -        "ModTime": "0",
//     +        "ModTime": "19",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:14",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:16](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:16",
//              "IsEscaped": true,
//              "LastObjectSize": "347",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "19",
//     +        "RefCount": "1"
//          },
//          "Value": {
//              "T": {
// u[0a93a145cde6085642b9867af6571289e2219a17:14](5)=
//     @@ -26,7 +26,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "e99d97053d8268b89d4aae03cdbdf37dce2377ae",
//     +                    "Hash": "46e48883d2fb86558fc9c995a4030d80a74bb287",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:15"
//                      },
//                      "Length": "1",
//     @@ -38,7 +38,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:14",
//              "LastObjectSize": "478",
//     -        "ModTime": "0",
//     +        "ModTime": "19",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:13](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "LastObjectSize": "345",
//     -        "ModTime": "0",
//     +        "ModTime": "19",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "9eb456b2e8129f89127830888840395eee5a9357",
//     +            "Hash": "b46749887776e048707146f91611c3c1ec6b92f9",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:14"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:3](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "LastObjectSize": "394",
//     -        "ModTime": "12",
//     +        "ModTime": "19",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "dce22f40663d34d28a7fcdf6f30696661cf0b8e9",
//     +                "Hash": "c99038591448d15b66060feb4a73f907656ce6e4",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:13"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -46,7 +46,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "e0ecd2521db1ce0d7ffad301f4813b481bdc98a3",
//     +                "Hash": "003266306dfb6c1b470f44ec76a3362405c14b76",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
