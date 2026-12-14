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
	table["k"] = x
	hook.Holds[0] = nil
}

func main(cur realm) {
	delete(table, "k")
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:8](-278)=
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
//     -                        "value": "k"
//     -                    }
//     -                },
//     -                "Value": {
//     -                    "T": {
//     -                        "@type": "/gno.PointerType",
//     -                        "Elt": {
//     -                            "@type": "/gno.RefType",
//     -                            "ID": "gno.land/r/test/holds.Thing"
//     -                        }
//     -                    },
//     -                    "V": {
//     -                        "@type": "/gno.PointerValue",
//     -                        "Base": {
//     -                            "@type": "/gno.RefValue",
//     -                            "Hash": "c2afbd3029f6186d76d97307977bc76f2d33352e",
//     -                            "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:16"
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
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "458",
//     -        "ModTime": "12",
//     +        "ModTime": "17",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:7](0)=
//     @@ -23,7 +23,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "e342df8018d1c94aafca7d8fb8b1fcf419745e87",
//     +            "Hash": "1172e48fa19962ff252d25090d4f537b235104d3",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:8"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -66,6 +66,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "91632a58ac095ad4f4da60aaaa21a9816ce1edd4",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  }
//              },
// d[0a93a145cde6085642b9867af6571289e2219a17:16](-345)
// d[0a93a145cde6085642b9867af6571289e2219a17:17](-342)
