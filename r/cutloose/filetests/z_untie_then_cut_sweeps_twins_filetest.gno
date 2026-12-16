// PKGPATH: gno.land/r/test/player
package player

import (
	"strings"
	"gno.land/r/cutloose/cutloose/v0"
)

func init(cur realm) {
	cutloose.Hang(cross(cur), cur.Address().String(), 3)
}

func main(cur realm) {
	me := cur.Address().String()
	cutloose.Cut(cross(cur), me, 3) // untie: twin B lets go of twin A
	println("untied; not reached now:", unreached(cutloose.Rig(me)))
	cutloose.Cut(cross(cur), me, 1) // now the barrel lets go of twin A
	println("cut rope 1; not reached now:", unreached(cutloose.Rig(me)))
}

// unreached lists the things the realm no longer reaches, from its own JSON.
func unreached(j string) string {
	out := ""
	for {
		i := strings.Index(j, `"name":"`)
		if i < 0 {
			return out
		}
		j = j[i+8:]
		k := strings.Index(j, `"`)
		name := j[:k]
		if strings.HasPrefix(j[k:], `","reached":false`) {
			if out != "" {
				out += ", "
			}
			out += name
		}
	}
}

// Output:
// untied; not reached now:
// cut rope 1; not reached now: Twin lantern A, Twin lantern B

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](5)=
//     @@ -22,6 +22,7 @@
//                  }
//              },
//              {
//     +            "N": "CAAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -55,7 +56,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "LastObjectSize": "614",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-128)=
//     @@ -5,23 +5,13 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52",
//              "LastObjectSize": "378",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](5)=
//     @@ -10,7 +10,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "e1985095540534a1a3408bd5a3a672cc8e3e58ff",
//     +                    "Hash": "326eac7b9ba0ab86ba489d733d4b7ce4e214bfa9",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52"
//                      },
//                      "Length": "1",
//     @@ -23,7 +23,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51",
//              "IsEscaped": true,
//              "LastObjectSize": "379",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "53",
//     +        "RefCount": "1"
//          }
//      }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "bf0e0a5ce4aabad074210108f3e9b5815b4f810b",
//     +            "Hash": "6ee745a85f7d356a5897461c191e821d6af751d8",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "80da766fbbe819d7d7ebddf7c298d3e5eee6a5c7",
//     +                    "Hash": "51c695277835872a871bf2f6fd168a8b98573ecf",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "a40be67b3bfe929dfefa81acd205223f9d38d71a",
//     +            "Hash": "d060035788471031b5d2502964107fc421226d17",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "5540e2116ab5e44d247f2de5f45322d35b4e0410",
//     +                    "Hash": "c883065b8327d29538d45209a62878909a496eca",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "41",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "57a6c6da87c02eb7fa9af07d7d2837403515d7ea",
//     +            "Hash": "239ded0d8c819a4c06f14b4ea2d17ae0949f98af",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "ca0a7c82c391d2f57872c761774e3eea2fca2ccc",
//     +                "Hash": "e09bb4038429bf604905e9fae41998f60bee18e0",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "e05d60961582c6ba69e2090c676920727dfec1ac",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](0)=
//     @@ -22,7 +22,7 @@
//                  }
//              },
//              {
//     -            "N": "CAAAAAAAAAA=",
//     +            "N": "CgAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -37,7 +37,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "3a6fb710d7a13d47ec5740168453d6c52ce01f72",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50"
//                      },
//                      "Length": "2",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-128)=
//     @@ -5,16 +5,6 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              },
//              {
//     @@ -38,7 +28,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50",
//              "LastObjectSize": "579",
//     -        "ModTime": "0",
//     +        "ModTime": "53",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "6ee745a85f7d356a5897461c191e821d6af751d8",
//     +            "Hash": "0eae3aaec0baff787e0b7e385242be778d2c95ea",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](0)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "51c695277835872a871bf2f6fd168a8b98573ecf",
//     +                    "Hash": "ebcf120e3bac9db5394e0c23de6268458d26460a",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d060035788471031b5d2502964107fc421226d17",
//     +            "Hash": "20eb89f970c5e8e8389858e8bccb791a4397d79a",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "c883065b8327d29538d45209a62878909a496eca",
//     +                    "Hash": "d4604e0de9a77004e4f0fa2119f8eb9d6f47372f",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "239ded0d8c819a4c06f14b4ea2d17ae0949f98af",
//     +            "Hash": "950d9924d92cf7b252e5fc2ad0d154e6d9e55aea",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "e09bb4038429bf604905e9fae41998f60bee18e0",
//     +                "Hash": "30712a8b3abe2e53f09beebbdc48563da6eba4ae",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,7 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "e05d60961582c6ba69e2090c676920727dfec1ac",
//     +                "Hash": "1a66ce557e06c00508366ffdec9818e8a6c67fc9",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-384)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-250)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
