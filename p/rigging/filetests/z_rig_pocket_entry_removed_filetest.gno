// PKGPATH: gno.land/r/test/holds
package holds

import "gno.land/p/cutloose/rigging/v0"

var rig *rigging.Rig

func init() {
	rig = rigging.Build(rigging.LevelShape(5, 0), 0)
	*rig.Slot(rigging.LevelShape(5, 0), 4) = nil
}

func main(cur realm) {
	rig.Pocket().Remove("p05")
	println("done")
}

// Output:
// done

// Realm:
// finalizerealm["gno.land/r/test/holds"]
// u[0a93a145cde6085642b9867af6571289e2219a17:13](5)=
//     @@ -12,7 +12,6 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "8c3c243b0f8e39f129b4fe1fdbf362a96f08eec6",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:14"
//                      },
//                      "Index": "0",
//     @@ -23,7 +22,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "LastObjectSize": "387",
//     -        "ModTime": "0",
//     +        "ModTime": "15",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:14](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:14",
//              "LastObjectSize": "344",
//     -        "ModTime": "0",
//     +        "ModTime": "15",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:13",
//              "RefCount": "1"
//          },
// u[0a93a145cde6085642b9867af6571289e2219a17:12](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:12",
//              "LastObjectSize": "343",
//     -        "ModTime": "0",
//     +        "ModTime": "15",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "bd1b67c72f5c8262a74c7896b12740ef277dfc12",
//     +            "Hash": "a2142a4f2c7f1e38fbd6564677b9442e60e40429",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:13"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:8](5)=
//     @@ -71,7 +71,7 @@
//                      "@type": "/gno.PointerValue",
//                      "Base": {
//                          "@type": "/gno.RefValue",
//     -                    "Hash": "ae71e4065b8d2704b31fbb08badceec19a267a03",
//     +                    "Hash": "558951e486c92d6504077cdf3008ad75318db805",
//                          "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:12"
//                      },
//                      "Index": "0",
//     @@ -82,7 +82,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:8",
//              "LastObjectSize": "941",
//     -        "ModTime": "0",
//     +        "ModTime": "15",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "RefCount": "1"
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:7](5)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:7",
//              "LastObjectSize": "350",
//     -        "ModTime": "0",
//     +        "ModTime": "15",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "RefCount": "1"
//          },
//     @@ -13,7 +13,7 @@
//              },
//              "V": {
//                  "@type": "/gno.RefValue",
//     -            "Hash": "991ebb18edf5c2feed6cefde95d1e653bf818ee9",
//     +            "Hash": "86216ab0ca26f051eaf1eaecbb3c234dd37720b0",
//                  "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:8"
//              }
//          }
// u[0a93a145cde6085642b9867af6571289e2219a17:3](0)=
//     @@ -2,7 +2,7 @@
//          "ObjectInfo": {
//              "ID": "0a93a145cde6085642b9867af6571289e2219a17:3",
//              "LastObjectSize": "400",
//     -        "ModTime": "6",
//     +        "ModTime": "15",
//              "OwnerID": "0a93a145cde6085642b9867af6571289e2219a17:2",
//              "RefCount": "1"
//          },
//     @@ -18,7 +18,7 @@
//                  "@type": "/gno.PointerValue",
//                  "Base": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "83012cfc36ad8c71904f6deb65a49f7ff4d8df17",
//     +                "Hash": "d6afbd67ae5198f149ae440be2177b06528e2089",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:7"
//                  },
//                  "Index": "0",
// u[0a93a145cde6085642b9867af6571289e2219a17:2](0)=
//     @@ -34,7 +34,7 @@
//                  },
//                  "V": {
//                      "@type": "/gno.RefValue",
//     -                "Hash": "fa450c70f62ae684677eba6b3b6003c17e57b345",
//     +                "Hash": "b90d3984af0ecc1f0cd79df75c83d31acf188b4c",
//                      "ObjectID": "0a93a145cde6085642b9867af6571289e2219a17:3"
//                  }
//              },
