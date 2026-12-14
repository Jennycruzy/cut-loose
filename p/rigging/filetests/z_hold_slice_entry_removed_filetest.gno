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
	shelf = append(shelf, x)
	hook.Holds[0] = nil
}

func main(cur realm) {
	shelf[0] = nil
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:16](-125)=
//     @@ -8,23 +8,13 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/r/test/holds.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "77f7fab31084fa0ed14834eadc47c5d1b20190a9",
//     -                    "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:17"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:16",
//              "LastObjectSize": "387",
//     -        "ModTime": "0",
//     +        "ModTime": "18",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:9](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:9",
//              "LastObjectSize": "417",
//     -        "ModTime": "12",
//     +        "ModTime": "18",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -22,7 +22,7 @@
//                  "@type": "/gno.SliceValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "483a74acb156bd9cf6b1f94b019f3cdd87104466",
//     +                "Hash": "b04addf170d640f94b891070cd22b361afa7f5eb",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:16"
//                  },
//                  "Length": "1",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -76,7 +76,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "fb867799e8111cf2e08897da828c4bc09323725d",
//     +                "Hash": "ec420958dddd751d9aea2d048a9672dec35ee016",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:9"
//                  }
//              },
// d[0a93a145cde6085642b9867af6571289e2219a17:17](-346)
// d[0a93a145cde6085642b9867af6571289e2219a17:18](-342)
