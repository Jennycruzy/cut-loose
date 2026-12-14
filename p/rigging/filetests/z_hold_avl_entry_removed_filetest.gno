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
	hook.Holds[0] = nil
}

func main(cur realm) {
	tree.Remove("k")
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:6](-130)=
//     @@ -7,23 +7,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/nt/avl/v0.Node"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "f221f87acb40f9e6823af3f5bde091a204c853cc",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:16"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "12",
//     +        "ModTime": "19",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:5",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "79e0b44cd8f70ac08f35e834628a03363bc31643",
//     +            "Hash": "b13999515178f78e32bfaa022c9da06e610af105",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:6"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "472fde650e1a2940783100aecbf29c836649014e",
//     +                "Hash": "2f8b2f6626b1bc355458046328e54de28fe11189",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:5"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -56,6 +56,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "dd56e88a7388875857f914752ab7ebf27d15b2ba",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:4"
//                  }
//              },
// d[0a93a145cde6085642b9867af6571289e2219a17:16](-343)
// d[0a93a145cde6085642b9867af6571289e2219a17:17](-687)
// d[0a93a145cde6085642b9867af6571289e2219a17:18](-346)
// d[0a93a145cde6085642b9867af6571289e2219a17:19](-342)
