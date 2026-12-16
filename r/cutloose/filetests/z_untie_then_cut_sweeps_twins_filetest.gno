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
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](5)=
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
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "LastObjectSize": "614",
//     -        "ModTime": "0",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-128)=
//     @@ -5,23 +5,13 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              }
//          ],
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50",
//              "LastObjectSize": "378",
//     -        "ModTime": "0",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](5)=
//     @@ -10,7 +10,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "bd3ceafe23053e1366e57817b73c6b8a5f1b63d7",
//     +                    "Hash": "64241d4b38c67996aaa3749f69f046fd5b61c9b5",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50"
//                      },
//                      "Length": "1",
//     @@ -23,7 +23,7 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49",
//              "IsEscaped": true,
//              "LastObjectSize": "379",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "51",
//     +        "RefCount": "1"
//          }
//      }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "9bedb72e32c7c0489ff1d8678bfae10602d30de9",
//     +            "Hash": "d47ce6a81e99541ec26c0ce6ce1bae154f7eede9",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "854e4993f327036c67f46eb7f4f16e17b76ee916",
//     +                    "Hash": "5af60989266ce6459fbec1df509634970b6bf4fe",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "8d176f2a7d8af0fb7c29d200ad4aaeaa726648d1",
//     +            "Hash": "afd943f521fa31511340be6312fb0845dcf042f4",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1756080fee3ccb161298cf02daf4b35a8eb56e7a",
//     +                    "Hash": "1a8fb3af5508e9cabbf60c7f528c605d6221e3d6",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7",
//              "LastObjectSize": "390",
//     -        "ModTime": "39",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "bd95d50377d772dbaf7c0e8393454b3eb655c31e",
//     +            "Hash": "49c70e15cf4f770ac802661c3d41c450cdcff3f0",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "eec56560e77ec3877633f9a222d53aa29c845b37",
//     +                "Hash": "a161715f273e4ba3f35e834db6e17afcb29dc387",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,6 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "432d32e39fb18cecc05ad1b2a71f88ee231d24ad",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47](0)=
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
//     -                    "Hash": "d8da6df04d414af20e96d6aaa46ca7e75339ac0f",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48"
//                      },
//                      "Length": "2",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48](-128)=
//     @@ -5,16 +5,6 @@
//                  "T": {
//                      "@type": "/gno.RefType",
//                      "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//     -            },
//     -            "V": {
//     -                "@type": "/gno.SliceValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49"
//     -                },
//     -                "Length": "1",
//     -                "Maxcap": "1",
//     -                "Offset": "0"
//                  }
//              },
//              {
//     @@ -38,7 +28,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:48",
//              "LastObjectSize": "579",
//     -        "ModTime": "0",
//     +        "ModTime": "51",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "d47ce6a81e99541ec26c0ce6ce1bae154f7eede9",
//     +            "Hash": "4fa682698444ae2ba1ce2f822ded47a503e0f909",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:47"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](0)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "5af60989266ce6459fbec1df509634970b6bf4fe",
//     +                    "Hash": "4b2dfef3a2501166b72d304101cbc17214069f03",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:46"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "afd943f521fa31511340be6312fb0845dcf042f4",
//     +            "Hash": "5b6429dfa01c0efca047773b6e1e3398fd8b7e25",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1a8fb3af5508e9cabbf60c7f528c605d6221e3d6",
//     +                    "Hash": "a76ec1b304d13a894517794182c7fabe5abe83c4",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//                      },
//                      "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "49c70e15cf4f770ac802661c3d41c450cdcff3f0",
//     +            "Hash": "0144e06cadcb6183d2c7213489d72c1587c41dd5",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:7"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "a161715f273e4ba3f35e834db6e17afcb29dc387",
//     +                "Hash": "c4b7c6494c35a9b83450c75db0a1ac93cecdeb5f",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -54,7 +54,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "432d32e39fb18cecc05ad1b2a71f88ee231d24ad",
//     +                "Hash": "0c2fa61f148ce00a4367b3af313904d964c94730",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:49](-384)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:50](-250)
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/test/player"]
