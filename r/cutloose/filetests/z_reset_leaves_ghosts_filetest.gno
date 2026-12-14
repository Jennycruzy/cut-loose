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
	_ = me
	cutloose.Cut(cross(cur), me, 1)
	println("cut rope 1; not reached now:", unreached(cutloose.Rig(me)))
	cutloose.Reset(cross(cur), me)
	println("reset")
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
// cut rope 1; not reached now: Twin lantern A, Twin lantern B
// reset

// Realm:
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](5)=
//     @@ -30,7 +30,6 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "1fab0179fa6344c20f14cdd7fe0ab4a4c4d76d37",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38"
//                      },
//                      "Length": "1",
//     @@ -77,6 +76,7 @@
//                  }
//              },
//              {
//     +            "N": "AgAAAAAAAAA=",
//                  "T": {
//                      "@type": "/gno.PrimitiveType",
//                      "value": "65536"
//     @@ -93,7 +93,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "LastObjectSize": "900",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-125)=
//     @@ -8,15 +8,6 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/cutloose/rigging/v0.Thing"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              },
//              {
//     @@ -42,7 +33,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44",
//              "LastObjectSize": "617",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45](5)=
//     @@ -3,8 +3,8 @@
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:45",
//              "IsEscaped": true,
//              "LastObjectSize": "356",
//     -        "ModTime": "0",
//     -        "RefCount": "2"
//     +        "ModTime": "52",
//     +        "RefCount": "1"
//          },
//          "Value": {
//              "T": {
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36",
//              "LastObjectSize": "353",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "1ba914759a5790e45377361c8d37b71d489e159b",
//     +            "Hash": "8dd352d9ad7f6a5db39150d546593164d8c034aa",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](5)=
//     @@ -22,7 +22,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "327bbb8162d37995ed2200035f7760d51019d6fa",
//     +                    "Hash": "d2d544886334620cb6dc64e51261a21a5787403e",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36"
//                      },
//                      "Index": "0",
//     @@ -64,7 +64,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35",
//              "LastObjectSize": "733",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "3fd14ec888033cb15e631d306357f6b9ee4130fb",
//     +            "Hash": "1ab44134c73e7476e1c152d9100c182f0c5f581c",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](0)=
//     @@ -12,7 +12,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "cfe4ba07dadd607661887f9db7bdd50db1a3017b",
//     +                    "Hash": "98357b973d75246616f999b15342f09596c2e012",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//                      },
//                      "Index": "0",
//     @@ -23,7 +23,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6",
//              "LastObjectSize": "390",
//     -        "ModTime": "33",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "9c89a9b625ad7a922bbd1f0905203e364f8387c1",
//     +            "Hash": "31ab4577fe6f0179c9263aa74f68ee9145354d4c",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "0fce40f4d62a64f76bb7fee96f326004398e55d3",
//     +                "Hash": "bde2b2ea364b779d9c731276a01a3bdb928aa2ea",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,6 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     +                "Hash": "b7808bed014db0b0138f062a9f3797666e04d4ca",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](5)=
//     @@ -43,7 +43,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "02b154186a8d49eead7d6784a433b18a3c229b96",
//     +                    "Hash": "3ffae2d3176f244ef2c4ba4807a7b07f72f7360b",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44"
//                      },
//                      "Length": "2",
//     @@ -55,7 +55,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43",
//              "LastObjectSize": "599",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "12afb4c68cef3a834204d276d9332053bceb2438",
//     +            "Hash": "741215363f26db432836181e23c51519972fa3e8",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "0490f292d14fde9ffebd89375e7993e9689d7d16",
//     +                    "Hash": "f9ecf948d48627c69e41130d5e3a4c3d82a1da81",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](5)=
//     @@ -42,7 +42,7 @@
//                      "@type": "/gno.SliceValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "eb6932c5d8db4a7beb7e66455c40308f4db643ca",
//     +                    "Hash": "5c823110836b0559321b718c4384a3ce547cafa6",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41"
//                      },
//                      "Length": "1",
//     @@ -54,7 +54,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40",
//              "LastObjectSize": "598",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "RefCount": "1"
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39",
//              "LastObjectSize": "355",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "6d4a681bcc9e7cee4020101ff6ed58a5bca6d13f",
//     +            "Hash": "6e466792dbc2d8471b80b3fb3dfed04db971572a",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](5)=
//     @@ -13,7 +13,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "15a9e7e55328e33f4d725770f4544f3f2b8209c4",
//     +                    "Hash": "c218281b9cfc6faf217a09c15cab75a35669adc3",
//                          "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39"
//                      },
//                      "Index": "0",
//     @@ -24,7 +24,7 @@
//          "ObjectInfo": {
//              "ID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38",
//              "LastObjectSize": "397",
//     -        "ModTime": "0",
//     +        "ModTime": "52",
//              "OwnerID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37",
//              "RefCount": "1"
//          }
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// finalizerealm["gno.land/r/cutloose/cutloose/v0"]
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6](-130)=
//     @@ -7,16 +7,6 @@
//                          "@type": "/gno.RefType",
//                          "ID": "gno.land/p/nt/avl/v0.Node"
//                      }
//     -            },
//     -            "V": {
//     -                "@type": "/gno.PointerValue",
//     -                "Base": {
//     -                    "@type": "/gno.RefValue",
//     -                    "Hash": "98357b973d75246616f999b15342f09596c2e012",
//     -                    "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34"
//     -                },
//     -                "Index": "0",
//     -                "TV": null
//                  }
//              }
//          ],
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5](0)=
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "31ab4577fe6f0179c9263aa74f68ee9145354d4c",
//     +            "Hash": "b83eda4c24d84a36186ee81285f015ae27ece77d",
//                  "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:6"
//              }
//          }
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4](0)=
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "bde2b2ea364b779d9c731276a01a3bdb928aa2ea",
//     +                "Hash": "83195827d7b628e935a42b90fe689cbf44e62807",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:5"
//                  },
//                  "Index": "0",
// u[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:2](0)=
//     @@ -44,7 +44,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "b7808bed014db0b0138f062a9f3797666e04d4ca",
//     +                "Hash": "92d96e110b319336dee7f7a339363d345b9c57a8",
//                      "ObjectID": "057eb0c7132c8f489d2d31615779f7a6e9e5fa17:4"
//                  }
//              },
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:34](-348)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:35](-738)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:36](-358)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:37](-905)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:38](-402)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:39](-360)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:40](-603)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:41](-402)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:42](-360)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:43](-604)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:44](-492)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:51](-355)
// d[057eb0c7132c8f489d2d31615779f7a6e9e5fa17:52](-462)
// finalizerealm["gno.land/r/test/player"]
