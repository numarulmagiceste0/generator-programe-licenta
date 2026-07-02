{-# OPTIONS_GHC -Wno-unrecognised-pragmas #-}
{-# HLINT ignore "Use camelCase" #-}
{-# HLINT ignore "Use foldr" #-}
{-# HLINT ignore "Eta reduce" #-}
{-# HLINT ignore "Use null" #-}
{-# OPTIONS_GHC -Wno-overlapping-patterns #-}
{-# HLINT ignore "Use foldl" #-}

module NBG where

import Algoritm

axioma_extensionalitatii :: Formula
axioma_extensionalitatii = Universal (Variabila "x1") (Universal (Variabila "y1") (Implicatie (Universal (Variabila "z1") (Echivalenta (Predicat "apartine" [Variabila "z1",
  Variabila "x1"]) (Predicat "apartine" [Variabila "z1", Variabila "y1"]))) (Conjunctie (Universal (Variabila "a1_1") (Echivalenta (Predicat "apartine" [Variabila "a1_1", Variabila
  "x1"]) (Predicat "apartine" [Variabila "a1_1", Variabila "y1"]))) (Universal (Variabila "a2_1") (Echivalenta (Predicat "apartine" [Variabila "x1", Variabila "a2_1"]) (Predicat
  "apartine" [Variabila "y1", Variabila "a2_1"]))))))

axioma_perechii :: Formula
axioma_perechii = Universal (Variabila "x2") (Universal (Variabila "y2") (Implicatie (Conjunctie (Existential (Variabila "b1_2") (Predicat "apartine" [Variabila "x2", Variabila
  "b1_2"])) (Existential (Variabila "b2_2") (Predicat "apartine" [Variabila "y2", Variabila "b2_2"]))) (Existential (Variabila "z2") (Conjunctie (Existential (Variabila "b3_2")
  (Predicat "apartine" [Variabila "z2", Variabila "b3_2"])) (Universal (Variabila "u2") (Echivalenta (Predicat "apartine" [Variabila "u2", Variabila "z2"]) (Disjunctie (Conjunctie
  (Universal (Variabila "a1_2") (Echivalenta (Predicat "apartine" [Variabila "a1_2", Variabila "u2"]) (Predicat "apartine" [Variabila "a1_2", Variabila "x2"]))) (Universal
  (Variabila "a2_2") (Echivalenta (Predicat "apartine" [Variabila "u2", Variabila "a2_2"]) (Predicat "apartine" [Variabila "x2", Variabila "a2_2"])))) (Conjunctie (Universal
  (Variabila "a3_2") (Echivalenta (Predicat "apartine" [Variabila "a3_2", Variabila "u2"]) (Predicat "apartine" [Variabila "a3_2", Variabila "y2"]))) (Universal (Variabila "a4_2")
  (Echivalenta (Predicat "apartine" [Variabila "u2", Variabila "a4_2"]) (Predicat "apartine" [Variabila "y2", Variabila "a4_2"])))))))))))

axioma_apartenentei :: Formula
axioma_apartenentei = Existential (Variabila "e3") (Universal (Variabila "z3") (Echivalenta (Predicat "apartine" [Variabila "z3", Variabila "e3"]) (Existential (Variabila "x3")
  (Existential (Variabila "y3") (Conjunctie (Predicat "apartine" [Variabila "x3", Variabila "y3"]) (Existential (Variabila "e1_3") (Existential (Variabila "e2_3") (Conjunctie
  (Conjunctie (Universal (Variabila "c1_3") (Echivalenta (Predicat "apartine" [Variabila "c1_3", Variabila "e1_3"]) (Conjunctie (Universal (Variabila "a1_3") (Echivalenta (Predicat
  "apartine" [Variabila "a1_3", Variabila "c1_3"]) (Predicat "apartine" [Variabila "a1_3", Variabila "x3"]))) (Universal (Variabila "a2_3") (Echivalenta (Predicat "apartine"
  [Variabila "c1_3", Variabila "a2_3"]) (Predicat "apartine" [Variabila "x3", Variabila "a2_3"])))))) (Universal (Variabila "d1_3") (Echivalenta (Predicat "apartine" [Variabila
  "d1_3", Variabila "e2_3"]) (Disjunctie (Conjunctie (Universal (Variabila "a3_3") (Echivalenta (Predicat "apartine" [Variabila "a3_3", Variabila "d1_3"]) (Predicat "apartine"
  [Variabila "a3_3", Variabila "x3"]))) (Universal (Variabila "a4_3") (Echivalenta (Predicat "apartine" [Variabila "d1_3", Variabila "a4_3"]) (Predicat "apartine" [Variabila "x3",
  Variabila "a4_3"])))) (Conjunctie (Universal (Variabila "a5_3") (Echivalenta (Predicat "apartine" [Variabila "a5_3", Variabila "d1_3"]) (Predicat "apartine" [Variabila "a5_3",
  Variabila "y3"]))) (Universal (Variabila "a6_3") (Echivalenta (Predicat "apartine" [Variabila "d1_3", Variabila "a6_3"]) (Predicat "apartine" [Variabila "y3", Variabila
  "a6_3"])))))))) (Universal (Variabila "d2_3") (Echivalenta (Predicat "apartine" [Variabila "d2_3", Variabila "z3"]) (Disjunctie (Conjunctie (Universal (Variabila "a7_3")
  (Echivalenta (Predicat "apartine" [Variabila "a7_3", Variabila "d2_3"]) (Predicat "apartine" [Variabila "a7_3", Variabila "e1_3"]))) (Universal (Variabila "a8_3") (Echivalenta
  (Predicat "apartine" [Variabila "d2_3", Variabila "a8_3"]) (Predicat "apartine" [Variabila "e1_3", Variabila "a8_3"])))) (Conjunctie (Universal (Variabila "a9_3") (Echivalenta
  (Predicat "apartine" [Variabila "a9_3", Variabila "d2_3"]) (Predicat "apartine" [Variabila "a9_3", Variabila "e2_3"]))) (Universal (Variabila "a10_3") (Echivalenta (Predicat
  "apartine" [Variabila "d2_3", Variabila "a10_3"]) (Predicat "apartine" [Variabila "e2_3", Variabila "a10_3"])))))))))))))))

axioma_intersectiei :: Formula
axioma_intersectiei = Universal (Variabila "x4") (Universal (Variabila "y4") (Existential (Variabila "z4") (Universal (Variabila "u4") (Echivalenta (Predicat "apartine" [Variabila
  "u4", Variabila "z4"]) (Conjunctie (Predicat "apartine" [Variabila "u4", Variabila "x4"]) (Predicat "apartine" [Variabila "u4", Variabila "y4"]))))))

axioma_complementului :: Formula
axioma_complementului = Universal (Variabila "x5") (Existential (Variabila "y5") (Universal (Variabila "u5") (Echivalenta (Predicat "apartine" [Variabila "u5", Variabila "y5"])
  (Negatie (Predicat "apartine" [Variabila "u5", Variabila "x5"])))))

axioma_domeniului :: Formula
axioma_domeniului = Universal (Variabila "x6") (Existential (Variabila "y6") (Universal (Variabila "u6") (Echivalenta (Predicat "apartine" [Variabila "u6", Variabila "y6"])
  (Existential (Variabila "v6") (Existential (Variabila "p6") (Conjunctie (Existential (Variabila "e1_6") (Existential (Variabila "e2_6") (Conjunctie (Conjunctie (Universal
  (Variabila "c1_6") (Echivalenta (Predicat "apartine" [Variabila "c1_6", Variabila "e1_6"]) (Conjunctie (Universal (Variabila "a1_6") (Echivalenta (Predicat "apartine" [Variabila
  "a1_6", Variabila "c1_6"]) (Predicat "apartine" [Variabila "a1_6", Variabila "u6"]))) (Universal (Variabila "a2_6") (Echivalenta (Predicat "apartine" [Variabila "c1_6", Variabila
  "a2_6"]) (Predicat "apartine" [Variabila "u6", Variabila "a2_6"])))))) (Universal (Variabila "d1_6") (Echivalenta (Predicat "apartine" [Variabila "d1_6", Variabila "e2_6"])
  (Disjunctie (Conjunctie (Universal (Variabila "a3_6") (Echivalenta (Predicat "apartine" [Variabila "a3_6", Variabila "d1_6"]) (Predicat "apartine" [Variabila "a3_6", Variabila
  "u6"]))) (Universal (Variabila "a4_6") (Echivalenta (Predicat "apartine" [Variabila "d1_6", Variabila "a4_6"]) (Predicat "apartine" [Variabila "u6", Variabila "a4_6"]))))
  (Conjunctie (Universal (Variabila "a5_6") (Echivalenta (Predicat "apartine" [Variabila "a5_6", Variabila "d1_6"]) (Predicat "apartine" [Variabila "a5_6", Variabila "v6"])))
  (Universal (Variabila "a6_6") (Echivalenta (Predicat "apartine" [Variabila "d1_6", Variabila "a6_6"]) (Predicat "apartine" [Variabila "v6", Variabila "a6_6"])))))))) (Universal
  (Variabila "d2_6") (Echivalenta (Predicat "apartine" [Variabila "d2_6", Variabila "p6"]) (Disjunctie (Conjunctie (Universal (Variabila "a7_6") (Echivalenta (Predicat "apartine"
  [Variabila "a7_6", Variabila "d2_6"]) (Predicat "apartine" [Variabila "a7_6", Variabila "e1_6"]))) (Universal (Variabila "a8_6") (Echivalenta (Predicat "apartine" [Variabila
  "d2_6", Variabila "a8_6"]) (Predicat "apartine" [Variabila "e1_6", Variabila "a8_6"])))) (Conjunctie (Universal (Variabila "a9_6") (Echivalenta (Predicat "apartine" [Variabila
  "a9_6", Variabila "d2_6"]) (Predicat "apartine" [Variabila "a9_6", Variabila "e2_6"]))) (Universal (Variabila "a10_6") (Echivalenta (Predicat "apartine" [Variabila "d2_6",
  Variabila "a10_6"]) (Predicat "apartine" [Variabila "e2_6", Variabila "a10_6"])))))))))) (Predicat "apartine" [Variabila "p6", Variabila "x6"])))))))

axioma_produsului :: Formula
axioma_produsului = Universal (Variabila "x7") (Existential (Variabila "y7") (Universal (Variabila "u7") (Echivalenta (Predicat "apartine" [Variabila "u7", Variabila "y7"])
  (Existential (Variabila "a7") (Existential (Variabila "b7") (Conjunctie (Existential (Variabila "e1_7") (Existential (Variabila "e2_7") (Conjunctie (Conjunctie (Universal
  (Variabila "c1_7") (Echivalenta (Predicat "apartine" [Variabila "c1_7", Variabila "e1_7"]) (Conjunctie (Universal (Variabila "a1_7") (Echivalenta (Predicat "apartine" [Variabila
  "a1_7", Variabila "c1_7"]) (Predicat "apartine" [Variabila "a1_7", Variabila "a7"]))) (Universal (Variabila "a2_7") (Echivalenta (Predicat "apartine" [Variabila "c1_7", Variabila
  "a2_7"]) (Predicat "apartine" [Variabila "a7", Variabila "a2_7"])))))) (Universal (Variabila "d1_7") (Echivalenta (Predicat "apartine" [Variabila "d1_7", Variabila "e2_7"])
  (Disjunctie (Conjunctie (Universal (Variabila "a3_7") (Echivalenta (Predicat "apartine" [Variabila "a3_7", Variabila "d1_7"]) (Predicat "apartine" [Variabila "a3_7", Variabila
  "a7"]))) (Universal (Variabila "a4_7") (Echivalenta (Predicat "apartine" [Variabila "d1_7", Variabila "a4_7"]) (Predicat "apartine" [Variabila "a7", Variabila "a4_7"]))))
  (Conjunctie (Universal (Variabila "a5_7") (Echivalenta (Predicat "apartine" [Variabila "a5_7", Variabila "d1_7"]) (Predicat "apartine" [Variabila "a5_7", Variabila "b7"])))
  (Universal (Variabila "a6_7") (Echivalenta (Predicat "apartine" [Variabila "d1_7", Variabila "a6_7"]) (Predicat "apartine" [Variabila "b7", Variabila "a6_7"])))))))) (Universal
  (Variabila "d2_7") (Echivalenta (Predicat "apartine" [Variabila "d2_7", Variabila "u7"]) (Disjunctie (Conjunctie (Universal (Variabila "a7_7") (Echivalenta (Predicat "apartine"
  [Variabila "a7_7", Variabila "d2_7"]) (Predicat "apartine" [Variabila "a7_7", Variabila "e1_7"]))) (Universal (Variabila "a8_7") (Echivalenta (Predicat "apartine" [Variabila
  "d2_7", Variabila "a8_7"]) (Predicat "apartine" [Variabila "e1_7", Variabila "a8_7"])))) (Conjunctie (Universal (Variabila "a9_7") (Echivalenta (Predicat "apartine" [Variabila
  "a9_7", Variabila "d2_7"]) (Predicat "apartine" [Variabila "a9_7", Variabila "e2_7"]))) (Universal (Variabila "a10_7") (Echivalenta (Predicat "apartine" [Variabila "d2_7",
  Variabila "a10_7"]) (Predicat "apartine" [Variabila "e2_7", Variabila "a10_7"])))))))))) (Predicat "apartine" [Variabila "a7", Variabila "x7"])))))))

axioma_permutarii_circulare :: Formula
axioma_permutarii_circulare = Universal (Variabila "x8") (Existential (Variabila "y8") (Universal (Variabila "a8") (Universal (Variabila "b8") (Universal (Variabila "c8")
  (Echivalenta (Existential (Variabila "t8") (Conjunctie (Existential (Variabila "f1_8") (Conjunctie (Existential (Variabila "e1_8") (Existential (Variabila "e2_8") (Conjunctie
  (Conjunctie (Universal (Variabila "c1_8") (Echivalenta (Predicat "apartine" [Variabila "c1_8", Variabila "e1_8"]) (Conjunctie (Universal (Variabila "a1_8") (Echivalenta (Predicat
  "apartine" [Variabila "a1_8", Variabila "c1_8"]) (Predicat "apartine" [Variabila "a1_8", Variabila "a8"]))) (Universal (Variabila "a2_8") (Echivalenta (Predicat "apartine"
  [Variabila "c1_8", Variabila "a2_8"]) (Predicat "apartine" [Variabila "a8", Variabila "a2_8"])))))) (Universal (Variabila "d1_8") (Echivalenta (Predicat "apartine" [Variabila
  "d1_8", Variabila "e2_8"]) (Disjunctie (Conjunctie (Universal (Variabila "a3_8") (Echivalenta (Predicat "apartine" [Variabila "a3_8", Variabila "d1_8"]) (Predicat "apartine"
  [Variabila "a3_8", Variabila "a8"]))) (Universal (Variabila "a4_8") (Echivalenta (Predicat "apartine" [Variabila "d1_8", Variabila "a4_8"]) (Predicat "apartine" [Variabila "a8",
  Variabila "a4_8"])))) (Conjunctie (Universal (Variabila "a5_8") (Echivalenta (Predicat "apartine" [Variabila "a5_8", Variabila "d1_8"]) (Predicat "apartine" [Variabila "a5_8",
  Variabila "b8"]))) (Universal (Variabila "a6_8") (Echivalenta (Predicat "apartine" [Variabila "d1_8", Variabila "a6_8"]) (Predicat "apartine" [Variabila "b8", Variabila
  "a6_8"])))))))) (Universal (Variabila "d2_8") (Echivalenta (Predicat "apartine" [Variabila "d2_8", Variabila "f1_8"]) (Disjunctie (Conjunctie (Universal (Variabila "a7_8")
  (Echivalenta (Predicat "apartine" [Variabila "a7_8", Variabila "d2_8"]) (Predicat "apartine" [Variabila "a7_8", Variabila "e1_8"]))) (Universal (Variabila "a8_8") (Echivalenta
  (Predicat "apartine" [Variabila "d2_8", Variabila "a8_8"]) (Predicat "apartine" [Variabila "e1_8", Variabila "a8_8"])))) (Conjunctie (Universal (Variabila "a9_8") (Echivalenta
  (Predicat "apartine" [Variabila "a9_8", Variabila "d2_8"]) (Predicat "apartine" [Variabila "a9_8", Variabila "e2_8"]))) (Universal (Variabila "a10_8") (Echivalenta (Predicat
  "apartine" [Variabila "d2_8", Variabila "a10_8"]) (Predicat "apartine" [Variabila "e2_8", Variabila "a10_8"])))))))))) (Existential (Variabila "e3_8") (Existential (Variabila
  "e4_8") (Conjunctie (Conjunctie (Universal (Variabila "c2_8") (Echivalenta (Predicat "apartine" [Variabila "c2_8", Variabila "e3_8"]) (Conjunctie (Universal (Variabila "a11_8")
  (Echivalenta (Predicat "apartine" [Variabila "a11_8", Variabila "c2_8"]) (Predicat "apartine" [Variabila "a11_8", Variabila "f1_8"]))) (Universal (Variabila "a12_8") (Echivalenta
  (Predicat "apartine" [Variabila "c2_8", Variabila "a12_8"]) (Predicat "apartine" [Variabila "f1_8", Variabila "a12_8"])))))) (Universal (Variabila "d3_8") (Echivalenta (Predicat
  "apartine" [Variabila "d3_8", Variabila "e4_8"]) (Disjunctie (Conjunctie (Universal (Variabila "a13_8") (Echivalenta (Predicat "apartine" [Variabila "a13_8", Variabila "d3_8"])
  (Predicat "apartine" [Variabila "a13_8", Variabila "f1_8"]))) (Universal (Variabila "a14_8") (Echivalenta (Predicat "apartine" [Variabila "d3_8", Variabila "a14_8"]) (Predicat
  "apartine" [Variabila "f1_8", Variabila "a14_8"])))) (Conjunctie (Universal (Variabila "a15_8") (Echivalenta (Predicat "apartine" [Variabila "a15_8", Variabila "d3_8"]) (Predicat
  "apartine" [Variabila "a15_8", Variabila "c8"]))) (Universal (Variabila "a16_8") (Echivalenta (Predicat "apartine" [Variabila "d3_8", Variabila "a16_8"]) (Predicat "apartine"
  [Variabila "c8", Variabila "a16_8"])))))))) (Universal (Variabila "d4_8") (Echivalenta (Predicat "apartine" [Variabila "d4_8", Variabila "t8"]) (Disjunctie (Conjunctie (Universal
  (Variabila "a17_8") (Echivalenta (Predicat "apartine" [Variabila "a17_8", Variabila "d4_8"]) (Predicat "apartine" [Variabila "a17_8", Variabila "e3_8"]))) (Universal (Variabila
  "a18_8") (Echivalenta (Predicat "apartine" [Variabila "d4_8", Variabila "a18_8"]) (Predicat "apartine" [Variabila "e3_8", Variabila "a18_8"])))) (Conjunctie (Universal (Variabila
  "a19_8") (Echivalenta (Predicat "apartine" [Variabila "a19_8", Variabila "d4_8"]) (Predicat "apartine" [Variabila "a19_8", Variabila "e4_8"]))) (Universal (Variabila "a20_8")
  (Echivalenta (Predicat "apartine" [Variabila "d4_8", Variabila "a20_8"]) (Predicat "apartine" [Variabila "e4_8", Variabila "a20_8"])))))))))))) (Predicat "apartine" [Variabila
  "t8", Variabila "y8"]))) (Existential (Variabila "s8") (Conjunctie (Existential (Variabila "f2_8") (Conjunctie (Existential (Variabila "e5_8") (Existential (Variabila "e6_8")
  (Conjunctie (Conjunctie (Universal (Variabila "c3_8") (Echivalenta (Predicat "apartine" [Variabila "c3_8", Variabila "e5_8"]) (Conjunctie (Universal (Variabila "a21_8")
  (Echivalenta (Predicat "apartine" [Variabila "a21_8", Variabila "c3_8"]) (Predicat "apartine" [Variabila "a21_8", Variabila "b8"]))) (Universal (Variabila "a22_8") (Echivalenta
  (Predicat "apartine" [Variabila "c3_8", Variabila "a22_8"]) (Predicat "apartine" [Variabila "b8", Variabila "a22_8"])))))) (Universal (Variabila "d5_8") (Echivalenta (Predicat
  "apartine" [Variabila "d5_8", Variabila "e6_8"]) (Disjunctie (Conjunctie (Universal (Variabila "a23_8") (Echivalenta (Predicat "apartine" [Variabila "a23_8", Variabila "d5_8"])
  (Predicat "apartine" [Variabila "a23_8", Variabila "b8"]))) (Universal (Variabila "a24_8") (Echivalenta (Predicat "apartine" [Variabila "d5_8", Variabila "a24_8"]) (Predicat
  "apartine" [Variabila "b8", Variabila "a24_8"])))) (Conjunctie (Universal (Variabila "a25_8") (Echivalenta (Predicat "apartine" [Variabila "a25_8", Variabila "d5_8"]) (Predicat
  "apartine" [Variabila "a25_8", Variabila "c8"]))) (Universal (Variabila "a26_8") (Echivalenta (Predicat "apartine" [Variabila "d5_8", Variabila "a26_8"]) (Predicat "apartine"
  [Variabila "c8", Variabila "a26_8"])))))))) (Universal (Variabila "d6_8") (Echivalenta (Predicat "apartine" [Variabila "d6_8", Variabila "f2_8"]) (Disjunctie (Conjunctie
  (Universal (Variabila "a27_8") (Echivalenta (Predicat "apartine" [Variabila "a27_8", Variabila "d6_8"]) (Predicat "apartine" [Variabila "a27_8", Variabila "e5_8"]))) (Universal
  (Variabila "a28_8") (Echivalenta (Predicat "apartine" [Variabila "d6_8", Variabila "a28_8"]) (Predicat "apartine" [Variabila "e5_8", Variabila "a28_8"])))) (Conjunctie (Universal
  (Variabila "a29_8") (Echivalenta (Predicat "apartine" [Variabila "a29_8", Variabila "d6_8"]) (Predicat "apartine" [Variabila "a29_8", Variabila "e6_8"]))) (Universal (Variabila
  "a30_8") (Echivalenta (Predicat "apartine" [Variabila "d6_8", Variabila "a30_8"]) (Predicat "apartine" [Variabila "e6_8", Variabila "a30_8"])))))))))) (Existential (Variabila
  "e7_8") (Existential (Variabila "e8_8") (Conjunctie (Conjunctie (Universal (Variabila "c4_8") (Echivalenta (Predicat "apartine" [Variabila "c4_8", Variabila "e7_8"]) (Conjunctie
  (Universal (Variabila "a31_8") (Echivalenta (Predicat "apartine" [Variabila "a31_8", Variabila "c4_8"]) (Predicat "apartine" [Variabila "a31_8", Variabila "f2_8"]))) (Universal
  (Variabila "a32_8") (Echivalenta (Predicat "apartine" [Variabila "c4_8", Variabila "a32_8"]) (Predicat "apartine" [Variabila "f2_8", Variabila "a32_8"])))))) (Universal
  (Variabila "d7_8") (Echivalenta (Predicat "apartine" [Variabila "d7_8", Variabila "e8_8"]) (Disjunctie (Conjunctie (Universal (Variabila "a33_8") (Echivalenta (Predicat
  "apartine" [Variabila "a33_8", Variabila "d7_8"]) (Predicat "apartine" [Variabila "a33_8", Variabila "f2_8"]))) (Universal (Variabila "a34_8") (Echivalenta (Predicat "apartine"
  [Variabila "d7_8", Variabila "a34_8"]) (Predicat "apartine" [Variabila "f2_8", Variabila "a34_8"])))) (Conjunctie (Universal (Variabila "a35_8") (Echivalenta (Predicat "apartine"
  [Variabila "a35_8", Variabila "d7_8"]) (Predicat "apartine" [Variabila "a35_8", Variabila "a8"]))) (Universal (Variabila "a36_8") (Echivalenta (Predicat "apartine" [Variabila
  "d7_8", Variabila "a36_8"]) (Predicat "apartine" [Variabila "a8", Variabila "a36_8"])))))))) (Universal (Variabila "d8_8") (Echivalenta (Predicat "apartine" [Variabila "d8_8",
  Variabila "s8"]) (Disjunctie (Conjunctie (Universal (Variabila "a37_8") (Echivalenta (Predicat "apartine" [Variabila "a37_8", Variabila "d8_8"]) (Predicat "apartine" [Variabila
  "a37_8", Variabila "e7_8"]))) (Universal (Variabila "a38_8") (Echivalenta (Predicat "apartine" [Variabila "d8_8", Variabila "a38_8"]) (Predicat "apartine" [Variabila "e7_8",
  Variabila "a38_8"])))) (Conjunctie (Universal (Variabila "a39_8") (Echivalenta (Predicat "apartine" [Variabila "a39_8", Variabila "d8_8"]) (Predicat "apartine" [Variabila
  "a39_8", Variabila "e8_8"]))) (Universal (Variabila "a40_8") (Echivalenta (Predicat "apartine" [Variabila "d8_8", Variabila "a40_8"]) (Predicat "apartine" [Variabila "e8_8",
  Variabila "a40_8"])))))))))))) (Predicat "apartine" [Variabila "s8", Variabila "x8"]))))))))

axioma_transpozitiei :: Formula
axioma_transpozitiei = Universal (Variabila "x9") (Existential (Variabila "y9") (Universal (Variabila "a9") (Universal (Variabila "b9") (Universal (Variabila "c9") (Echivalenta
  (Existential (Variabila "t9") (Conjunctie (Existential (Variabila "f1_9") (Conjunctie (Existential (Variabila "e1_9") (Existential (Variabila "e2_9") (Conjunctie (Conjunctie
  (Universal (Variabila "c1_9") (Echivalenta (Predicat "apartine" [Variabila "c1_9", Variabila "e1_9"]) (Conjunctie (Universal (Variabila "a1_9") (Echivalenta (Predicat "apartine"
  [Variabila "a1_9", Variabila "c1_9"]) (Predicat "apartine" [Variabila "a1_9", Variabila "a9"]))) (Universal (Variabila "a2_9") (Echivalenta (Predicat "apartine" [Variabila
  "c1_9", Variabila "a2_9"]) (Predicat "apartine" [Variabila "a9", Variabila "a2_9"])))))) (Universal (Variabila "d1_9") (Echivalenta (Predicat "apartine" [Variabila "d1_9",
  Variabila "e2_9"]) (Disjunctie (Conjunctie (Universal (Variabila "a3_9") (Echivalenta (Predicat "apartine" [Variabila "a3_9", Variabila "d1_9"]) (Predicat "apartine" [Variabila
  "a3_9", Variabila "a9"]))) (Universal (Variabila "a4_9") (Echivalenta (Predicat "apartine" [Variabila "d1_9", Variabila "a4_9"]) (Predicat "apartine" [Variabila "a9", Variabila
  "a4_9"])))) (Conjunctie (Universal (Variabila "a5_9") (Echivalenta (Predicat "apartine" [Variabila "a5_9", Variabila "d1_9"]) (Predicat "apartine" [Variabila "a5_9", Variabila
  "b9"]))) (Universal (Variabila "a6_9") (Echivalenta (Predicat "apartine" [Variabila "d1_9", Variabila "a6_9"]) (Predicat "apartine" [Variabila "b9", Variabila "a6_9"]))))))))
  (Universal (Variabila "d2_9") (Echivalenta (Predicat "apartine" [Variabila "d2_9", Variabila "f1_9"]) (Disjunctie (Conjunctie (Universal (Variabila "a7_9") (Echivalenta (Predicat
  "apartine" [Variabila "a7_9", Variabila "d2_9"]) (Predicat "apartine" [Variabila "a7_9", Variabila "e1_9"]))) (Universal (Variabila "a8_9") (Echivalenta (Predicat "apartine"
  [Variabila "d2_9", Variabila "a8_9"]) (Predicat "apartine" [Variabila "e1_9", Variabila "a8_9"])))) (Conjunctie (Universal (Variabila "a9_9") (Echivalenta (Predicat "apartine"
  [Variabila "a9_9", Variabila "d2_9"]) (Predicat "apartine" [Variabila "a9_9", Variabila "e2_9"]))) (Universal (Variabila "a10_9") (Echivalenta (Predicat "apartine" [Variabila
  "d2_9", Variabila "a10_9"]) (Predicat "apartine" [Variabila "e2_9", Variabila "a10_9"])))))))))) (Existential (Variabila "e3_9") (Existential (Variabila "e4_9") (Conjunctie
  (Conjunctie (Universal (Variabila "c2_9") (Echivalenta (Predicat "apartine" [Variabila "c2_9", Variabila "e3_9"]) (Conjunctie (Universal (Variabila "a11_9") (Echivalenta
  (Predicat "apartine" [Variabila "a11_9", Variabila "c2_9"]) (Predicat "apartine" [Variabila "a11_9", Variabila "f1_9"]))) (Universal (Variabila "a12_9") (Echivalenta (Predicat
  "apartine" [Variabila "c2_9", Variabila "a12_9"]) (Predicat "apartine" [Variabila "f1_9", Variabila "a12_9"])))))) (Universal (Variabila "d3_9") (Echivalenta (Predicat "apartine"
  [Variabila "d3_9", Variabila "e4_9"]) (Disjunctie (Conjunctie (Universal (Variabila "a13_9") (Echivalenta (Predicat "apartine" [Variabila "a13_9", Variabila "d3_9"]) (Predicat
  "apartine" [Variabila "a13_9", Variabila "f1_9"]))) (Universal (Variabila "a14_9") (Echivalenta (Predicat "apartine" [Variabila "d3_9", Variabila "a14_9"]) (Predicat "apartine"
  [Variabila "f1_9", Variabila "a14_9"])))) (Conjunctie (Universal (Variabila "a15_9") (Echivalenta (Predicat "apartine" [Variabila "a15_9", Variabila "d3_9"]) (Predicat "apartine"
  [Variabila "a15_9", Variabila "c9"]))) (Universal (Variabila "a16_9") (Echivalenta (Predicat "apartine" [Variabila "d3_9", Variabila "a16_9"]) (Predicat "apartine" [Variabila
  "c9", Variabila "a16_9"])))))))) (Universal (Variabila "d4_9") (Echivalenta (Predicat "apartine" [Variabila "d4_9", Variabila "t9"]) (Disjunctie (Conjunctie (Universal (Variabila
  "a17_9") (Echivalenta (Predicat "apartine" [Variabila "a17_9", Variabila "d4_9"]) (Predicat "apartine" [Variabila "a17_9", Variabila "e3_9"]))) (Universal (Variabila "a18_9")
  (Echivalenta (Predicat "apartine" [Variabila "d4_9", Variabila "a18_9"]) (Predicat "apartine" [Variabila "e3_9", Variabila "a18_9"])))) (Conjunctie (Universal (Variabila "a19_9")
  (Echivalenta (Predicat "apartine" [Variabila "a19_9", Variabila "d4_9"]) (Predicat "apartine" [Variabila "a19_9", Variabila "e4_9"]))) (Universal (Variabila "a20_9") (Echivalenta
  (Predicat "apartine" [Variabila "d4_9", Variabila "a20_9"]) (Predicat "apartine" [Variabila "e4_9", Variabila "a20_9"])))))))))))) (Predicat "apartine" [Variabila "t9", Variabila
  "y9"]))) (Existential (Variabila "s9") (Conjunctie (Existential (Variabila "f2_9") (Conjunctie (Existential (Variabila "e5_9") (Existential (Variabila "e6_9") (Conjunctie
  (Conjunctie (Universal (Variabila "c3_9") (Echivalenta (Predicat "apartine" [Variabila "c3_9", Variabila "e5_9"]) (Conjunctie (Universal (Variabila "a21_9") (Echivalenta
  (Predicat "apartine" [Variabila "a21_9", Variabila "c3_9"]) (Predicat "apartine" [Variabila "a21_9", Variabila "a9"]))) (Universal (Variabila "a22_9") (Echivalenta (Predicat
  "apartine" [Variabila "c3_9", Variabila "a22_9"]) (Predicat "apartine" [Variabila "a9", Variabila "a22_9"])))))) (Universal (Variabila "d5_9") (Echivalenta (Predicat "apartine"
  [Variabila "d5_9", Variabila "e6_9"]) (Disjunctie (Conjunctie (Universal (Variabila "a23_9") (Echivalenta (Predicat "apartine" [Variabila "a23_9", Variabila "d5_9"]) (Predicat
  "apartine" [Variabila "a23_9", Variabila "a9"]))) (Universal (Variabila "a24_9") (Echivalenta (Predicat "apartine" [Variabila "d5_9", Variabila "a24_9"]) (Predicat "apartine"
  [Variabila "a9", Variabila "a24_9"])))) (Conjunctie (Universal (Variabila "a25_9") (Echivalenta (Predicat "apartine" [Variabila "a25_9", Variabila "d5_9"]) (Predicat "apartine"
  [Variabila "a25_9", Variabila "c9"]))) (Universal (Variabila "a26_9") (Echivalenta (Predicat "apartine" [Variabila "d5_9", Variabila "a26_9"]) (Predicat "apartine" [Variabila
  "c9", Variabila "a26_9"])))))))) (Universal (Variabila "d6_9") (Echivalenta (Predicat "apartine" [Variabila "d6_9", Variabila "f2_9"]) (Disjunctie (Conjunctie (Universal
  (Variabila "a27_9") (Echivalenta (Predicat "apartine" [Variabila "a27_9", Variabila "d6_9"]) (Predicat "apartine" [Variabila "a27_9", Variabila "e5_9"]))) (Universal (Variabila
  "a28_9") (Echivalenta (Predicat "apartine" [Variabila "d6_9", Variabila "a28_9"]) (Predicat "apartine" [Variabila "e5_9", Variabila "a28_9"])))) (Conjunctie (Universal (Variabila
  "a29_9") (Echivalenta (Predicat "apartine" [Variabila "a29_9", Variabila "d6_9"]) (Predicat "apartine" [Variabila "a29_9", Variabila "e6_9"]))) (Universal (Variabila "a30_9")
  (Echivalenta (Predicat "apartine" [Variabila "d6_9", Variabila "a30_9"]) (Predicat "apartine" [Variabila "e6_9", Variabila "a30_9"])))))))))) (Existential (Variabila "e7_9")
  (Existential (Variabila "e8_9") (Conjunctie (Conjunctie (Universal (Variabila "c4_9") (Echivalenta (Predicat "apartine" [Variabila "c4_9", Variabila "e7_9"]) (Conjunctie
  (Universal (Variabila "a31_9") (Echivalenta (Predicat "apartine" [Variabila "a31_9", Variabila "c4_9"]) (Predicat "apartine" [Variabila "a31_9", Variabila "f2_9"]))) (Universal
  (Variabila "a32_9") (Echivalenta (Predicat "apartine" [Variabila "c4_9", Variabila "a32_9"]) (Predicat "apartine" [Variabila "f2_9", Variabila "a32_9"])))))) (Universal
  (Variabila "d7_9") (Echivalenta (Predicat "apartine" [Variabila "d7_9", Variabila "e8_9"]) (Disjunctie (Conjunctie (Universal (Variabila "a33_9") (Echivalenta (Predicat
  "apartine" [Variabila "a33_9", Variabila "d7_9"]) (Predicat "apartine" [Variabila "a33_9", Variabila "f2_9"]))) (Universal (Variabila "a34_9") (Echivalenta (Predicat "apartine"
  [Variabila "d7_9", Variabila "a34_9"]) (Predicat "apartine" [Variabila "f2_9", Variabila "a34_9"])))) (Conjunctie (Universal (Variabila "a35_9") (Echivalenta (Predicat "apartine"
  [Variabila "a35_9", Variabila "d7_9"]) (Predicat "apartine" [Variabila "a35_9", Variabila "b9"]))) (Universal (Variabila "a36_9") (Echivalenta (Predicat "apartine" [Variabila
  "d7_9", Variabila "a36_9"]) (Predicat "apartine" [Variabila "b9", Variabila "a36_9"])))))))) (Universal (Variabila "d8_9") (Echivalenta (Predicat "apartine" [Variabila "d8_9",
  Variabila "s9"]) (Disjunctie (Conjunctie (Universal (Variabila "a37_9") (Echivalenta (Predicat "apartine" [Variabila "a37_9", Variabila "d8_9"]) (Predicat "apartine" [Variabila
  "a37_9", Variabila "e7_9"]))) (Universal (Variabila "a38_9") (Echivalenta (Predicat "apartine" [Variabila "d8_9", Variabila "a38_9"]) (Predicat "apartine" [Variabila "e7_9",
  Variabila "a38_9"])))) (Conjunctie (Universal (Variabila "a39_9") (Echivalenta (Predicat "apartine" [Variabila "a39_9", Variabila "d8_9"]) (Predicat "apartine" [Variabila
  "a39_9", Variabila "e8_9"]))) (Universal (Variabila "a40_9") (Echivalenta (Predicat "apartine" [Variabila "d8_9", Variabila "a40_9"]) (Predicat "apartine" [Variabila "e8_9",
  Variabila "a40_9"])))))))))))) (Predicat "apartine" [Variabila "s9", Variabila "x9"]))))))))

axioma_fundatiei :: Formula
axioma_fundatiei = Universal (Variabila "x10") (Implicatie (Conjunctie (Existential (Variabila "b1_10") (Predicat "apartine" [Variabila "x10", Variabila "b1_10"])) (Negatie
  (Universal (Variabila "g1_10") (Negatie (Predicat "apartine" [Variabila "g1_10", Variabila "x10"]))))) (Existential (Variabila "y10") (Conjunctie (Predicat "apartine" [Variabila
  "y10", Variabila "x10"]) (Universal (Variabila "z10") (Negatie (Conjunctie (Predicat "apartine" [Variabila "z10", Variabila "y10"]) (Predicat "apartine" [Variabila "z10",
  Variabila "x10"])))))))

axioma_inlocuirii :: Formula
axioma_inlocuirii = Universal (Variabila "f11") (Universal (Variabila "x11") (Implicatie (Conjunctie (Conjunctie (Universal (Variabila "h1_11") (Implicatie (Predicat "apartine"
  [Variabila "h1_11", Variabila "f11"]) (Existential (Variabila "h2_11") (Existential (Variabila "h3_11") (Existential (Variabila "e1_11") (Existential (Variabila "e2_11")
  (Conjunctie (Conjunctie (Universal (Variabila "c1_11") (Echivalenta (Predicat "apartine" [Variabila "c1_11", Variabila "e1_11"]) (Conjunctie (Universal (Variabila "a1_11")
  (Echivalenta (Predicat "apartine" [Variabila "a1_11", Variabila "c1_11"]) (Predicat "apartine" [Variabila "a1_11", Variabila "h2_11"]))) (Universal (Variabila "a2_11")
  (Echivalenta (Predicat "apartine" [Variabila "c1_11", Variabila "a2_11"]) (Predicat "apartine" [Variabila "h2_11", Variabila "a2_11"])))))) (Universal (Variabila "d1_11")
  (Echivalenta (Predicat "apartine" [Variabila "d1_11", Variabila "e2_11"]) (Disjunctie (Conjunctie (Universal (Variabila "a3_11") (Echivalenta (Predicat "apartine" [Variabila
  "a3_11", Variabila "d1_11"]) (Predicat "apartine" [Variabila "a3_11", Variabila "h2_11"]))) (Universal (Variabila "a4_11") (Echivalenta (Predicat "apartine" [Variabila "d1_11",
  Variabila "a4_11"]) (Predicat "apartine" [Variabila "h2_11", Variabila "a4_11"])))) (Conjunctie (Universal (Variabila "a5_11") (Echivalenta (Predicat "apartine" [Variabila
  "a5_11", Variabila "d1_11"]) (Predicat "apartine" [Variabila "a5_11", Variabila "h3_11"]))) (Universal (Variabila "a6_11") (Echivalenta (Predicat "apartine" [Variabila "d1_11",
  Variabila "a6_11"]) (Predicat "apartine" [Variabila "h3_11", Variabila "a6_11"])))))))) (Universal (Variabila "d2_11") (Echivalenta (Predicat "apartine" [Variabila "d2_11",
  Variabila "h1_11"]) (Disjunctie (Conjunctie (Universal (Variabila "a7_11") (Echivalenta (Predicat "apartine" [Variabila "a7_11", Variabila "d2_11"]) (Predicat "apartine"
  [Variabila "a7_11", Variabila "e1_11"]))) (Universal (Variabila "a8_11") (Echivalenta (Predicat "apartine" [Variabila "d2_11", Variabila "a8_11"]) (Predicat "apartine" [Variabila
  "e1_11", Variabila "a8_11"])))) (Conjunctie (Universal (Variabila "a9_11") (Echivalenta (Predicat "apartine" [Variabila "a9_11", Variabila "d2_11"]) (Predicat "apartine"
  [Variabila "a9_11", Variabila "e2_11"]))) (Universal (Variabila "a10_11") (Echivalenta (Predicat "apartine" [Variabila "d2_11", Variabila "a10_11"]) (Predicat "apartine"
  [Variabila "e2_11", Variabila "a10_11"])))))))))))))) (Universal (Variabila "i1_11") (Universal (Variabila "i2_11") (Universal (Variabila "i3_11") (Implicatie (Conjunctie
  (Existential (Variabila "i4_11") (Conjunctie (Existential (Variabila "e3_11") (Existential (Variabila "e4_11") (Conjunctie (Conjunctie (Universal (Variabila "c2_11") (Echivalenta
  (Predicat "apartine" [Variabila "c2_11", Variabila "e3_11"]) (Conjunctie (Universal (Variabila "a11_11") (Echivalenta (Predicat "apartine" [Variabila "a11_11", Variabila
  "c2_11"]) (Predicat "apartine" [Variabila "a11_11", Variabila "i1_11"]))) (Universal (Variabila "a12_11") (Echivalenta (Predicat "apartine" [Variabila "c2_11", Variabila
  "a12_11"]) (Predicat "apartine" [Variabila "i1_11", Variabila "a12_11"])))))) (Universal (Variabila "d3_11") (Echivalenta (Predicat "apartine" [Variabila "d3_11", Variabila
  "e4_11"]) (Disjunctie (Conjunctie (Universal (Variabila "a13_11") (Echivalenta (Predicat "apartine" [Variabila "a13_11", Variabila "d3_11"]) (Predicat "apartine" [Variabila
  "a13_11", Variabila "i1_11"]))) (Universal (Variabila "a14_11") (Echivalenta (Predicat "apartine" [Variabila "d3_11", Variabila "a14_11"]) (Predicat "apartine" [Variabila
  "i1_11", Variabila "a14_11"])))) (Conjunctie (Universal (Variabila "a15_11") (Echivalenta (Predicat "apartine" [Variabila "a15_11", Variabila "d3_11"]) (Predicat "apartine"
  [Variabila "a15_11", Variabila "i2_11"]))) (Universal (Variabila "a16_11") (Echivalenta (Predicat "apartine" [Variabila "d3_11", Variabila "a16_11"]) (Predicat "apartine"
  [Variabila "i2_11", Variabila "a16_11"])))))))) (Universal (Variabila "d4_11") (Echivalenta (Predicat "apartine" [Variabila "d4_11", Variabila "i4_11"]) (Disjunctie (Conjunctie
  (Universal (Variabila "a17_11") (Echivalenta (Predicat "apartine" [Variabila "a17_11", Variabila "d4_11"]) (Predicat "apartine" [Variabila "a17_11", Variabila "e3_11"])))
  (Universal (Variabila "a18_11") (Echivalenta (Predicat "apartine" [Variabila "d4_11", Variabila "a18_11"]) (Predicat "apartine" [Variabila "e3_11", Variabila "a18_11"]))))
  (Conjunctie (Universal (Variabila "a19_11") (Echivalenta (Predicat "apartine" [Variabila "a19_11", Variabila "d4_11"]) (Predicat "apartine" [Variabila "a19_11", Variabila
  "e4_11"]))) (Universal (Variabila "a20_11") (Echivalenta (Predicat "apartine" [Variabila "d4_11", Variabila "a20_11"]) (Predicat "apartine" [Variabila "e4_11", Variabila
  "a20_11"])))))))))) (Predicat "apartine" [Variabila "i4_11", Variabila "f11"]))) (Existential (Variabila "i5_11") (Conjunctie (Existential (Variabila "e5_11") (Existential
  (Variabila "e6_11") (Conjunctie (Conjunctie (Universal (Variabila "c3_11") (Echivalenta (Predicat "apartine" [Variabila "c3_11", Variabila "e5_11"]) (Conjunctie (Universal
  (Variabila "a21_11") (Echivalenta (Predicat "apartine" [Variabila "a21_11", Variabila "c3_11"]) (Predicat "apartine" [Variabila "a21_11", Variabila "i1_11"]))) (Universal
  (Variabila "a22_11") (Echivalenta (Predicat "apartine" [Variabila "c3_11", Variabila "a22_11"]) (Predicat "apartine" [Variabila "i1_11", Variabila "a22_11"])))))) (Universal
  (Variabila "d5_11") (Echivalenta (Predicat "apartine" [Variabila "d5_11", Variabila "e6_11"]) (Disjunctie (Conjunctie (Universal (Variabila "a23_11") (Echivalenta (Predicat
  "apartine" [Variabila "a23_11", Variabila "d5_11"]) (Predicat "apartine" [Variabila "a23_11", Variabila "i1_11"]))) (Universal (Variabila "a24_11") (Echivalenta (Predicat
  "apartine" [Variabila "d5_11", Variabila "a24_11"]) (Predicat "apartine" [Variabila "i1_11", Variabila "a24_11"])))) (Conjunctie (Universal (Variabila "a25_11") (Echivalenta
  (Predicat "apartine" [Variabila "a25_11", Variabila "d5_11"]) (Predicat "apartine" [Variabila "a25_11", Variabila "i3_11"]))) (Universal (Variabila "a26_11") (Echivalenta
  (Predicat "apartine" [Variabila "d5_11", Variabila "a26_11"]) (Predicat "apartine" [Variabila "i3_11", Variabila "a26_11"])))))))) (Universal (Variabila "d6_11") (Echivalenta
  (Predicat "apartine" [Variabila "d6_11", Variabila "i5_11"]) (Disjunctie (Conjunctie (Universal (Variabila "a27_11") (Echivalenta (Predicat "apartine" [Variabila "a27_11",
  Variabila "d6_11"]) (Predicat "apartine" [Variabila "a27_11", Variabila "e5_11"]))) (Universal (Variabila "a28_11") (Echivalenta (Predicat "apartine" [Variabila "d6_11",
  Variabila "a28_11"]) (Predicat "apartine" [Variabila "e5_11", Variabila "a28_11"])))) (Conjunctie (Universal (Variabila "a29_11") (Echivalenta (Predicat "apartine" [Variabila
  "a29_11", Variabila "d6_11"]) (Predicat "apartine" [Variabila "a29_11", Variabila "e6_11"]))) (Universal (Variabila "a30_11") (Echivalenta (Predicat "apartine" [Variabila
  "d6_11", Variabila "a30_11"]) (Predicat "apartine" [Variabila "e6_11", Variabila "a30_11"])))))))))) (Predicat "apartine" [Variabila "i5_11", Variabila "f11"])))) (Conjunctie
  (Universal (Variabila "a31_11") (Echivalenta (Predicat "apartine" [Variabila "a31_11", Variabila "i2_11"]) (Predicat "apartine" [Variabila "a31_11", Variabila "i3_11"])))
  (Universal (Variabila "a32_11") (Echivalenta (Predicat "apartine" [Variabila "i2_11", Variabila "a32_11"]) (Predicat "apartine" [Variabila "i3_11", Variabila "a32_11"])))))))))
  (Existential (Variabila "b1_11") (Predicat "apartine" [Variabila "x11", Variabila "b1_11"]))) (Existential (Variabila "i11") (Conjunctie (Universal (Variabila "j1_11")
  (Echivalenta (Predicat "apartine" [Variabila "j1_11", Variabila "i11"]) (Existential (Variabila "j2_11") (Conjunctie (Predicat "apartine" [Variabila "j2_11", Variabila "x11"])
  (Existential (Variabila "j3_11") (Conjunctie (Existential (Variabila "e7_11") (Existential (Variabila "e8_11") (Conjunctie (Conjunctie (Universal (Variabila "c4_11") (Echivalenta
  (Predicat "apartine" [Variabila "c4_11", Variabila "e7_11"]) (Conjunctie (Universal (Variabila "a33_11") (Echivalenta (Predicat "apartine" [Variabila "a33_11", Variabila
  "c4_11"]) (Predicat "apartine" [Variabila "a33_11", Variabila "j2_11"]))) (Universal (Variabila "a34_11") (Echivalenta (Predicat "apartine" [Variabila "c4_11", Variabila
  "a34_11"]) (Predicat "apartine" [Variabila "j2_11", Variabila "a34_11"])))))) (Universal (Variabila "d7_11") (Echivalenta (Predicat "apartine" [Variabila "d7_11", Variabila
  "e8_11"]) (Disjunctie (Conjunctie (Universal (Variabila "a35_11") (Echivalenta (Predicat "apartine" [Variabila "a35_11", Variabila "d7_11"]) (Predicat "apartine" [Variabila
  "a35_11", Variabila "j2_11"]))) (Universal (Variabila "a36_11") (Echivalenta (Predicat "apartine" [Variabila "d7_11", Variabila "a36_11"]) (Predicat "apartine" [Variabila
  "j2_11", Variabila "a36_11"])))) (Conjunctie (Universal (Variabila "a37_11") (Echivalenta (Predicat "apartine" [Variabila "a37_11", Variabila "d7_11"]) (Predicat "apartine"
  [Variabila "a37_11", Variabila "j1_11"]))) (Universal (Variabila "a38_11") (Echivalenta (Predicat "apartine" [Variabila "d7_11", Variabila "a38_11"]) (Predicat "apartine"
  [Variabila "j1_11", Variabila "a38_11"])))))))) (Universal (Variabila "d8_11") (Echivalenta (Predicat "apartine" [Variabila "d8_11", Variabila "j3_11"]) (Disjunctie (Conjunctie
  (Universal (Variabila "a39_11") (Echivalenta (Predicat "apartine" [Variabila "a39_11", Variabila "d8_11"]) (Predicat "apartine" [Variabila "a39_11", Variabila "e7_11"])))
  (Universal (Variabila "a40_11") (Echivalenta (Predicat "apartine" [Variabila "d8_11", Variabila "a40_11"]) (Predicat "apartine" [Variabila "e7_11", Variabila "a40_11"]))))
  (Conjunctie (Universal (Variabila "a41_11") (Echivalenta (Predicat "apartine" [Variabila "a41_11", Variabila "d8_11"]) (Predicat "apartine" [Variabila "a41_11", Variabila
  "e8_11"]))) (Universal (Variabila "a42_11") (Echivalenta (Predicat "apartine" [Variabila "d8_11", Variabila "a42_11"]) (Predicat "apartine" [Variabila "e8_11", Variabila
  "a42_11"])))))))))) (Predicat "apartine" [Variabila "j3_11", Variabila "f11"]))))))) (Existential (Variabila "b2_11") (Predicat "apartine" [Variabila "i11", Variabila
  "b2_11"]))))))

axioma_reuniunii :: Formula
axioma_reuniunii = Universal (Variabila "x12") (Implicatie (Existential (Variabila "b1_12") (Predicat "apartine" [Variabila "x12", Variabila "b1_12"])) (Existential (Variabila
  "y12") (Conjunctie (Existential (Variabila "b2_12") (Predicat "apartine" [Variabila "y12", Variabila "b2_12"])) (Universal (Variabila "z12") (Echivalenta (Predicat "apartine"
  [Variabila "z12", Variabila "y12"]) (Existential (Variabila "u12") (Conjunctie (Predicat "apartine" [Variabila "u12", Variabila "x12"]) (Predicat "apartine" [Variabila "z12",
  Variabila "u12"]))))))))

axioma_multimii_putere :: Formula
axioma_multimii_putere = Universal (Variabila "x13") (Implicatie (Existential (Variabila "b1_13") (Predicat "apartine" [Variabila "x13", Variabila "b1_13"])) (Existential
  (Variabila "y13") (Conjunctie (Existential (Variabila "b2_13") (Predicat "apartine" [Variabila "y13", Variabila "b2_13"])) (Universal (Variabila "z13") (Echivalenta (Predicat
  "apartine" [Variabila "z13", Variabila "y13"]) (Universal (Variabila "u13") (Implicatie (Predicat "apartine" [Variabila "u13", Variabila "z13"]) (Predicat "apartine" [Variabila
  "u13", Variabila "x13"]))))))))

axioma_infinitului :: Formula
axioma_infinitului = Existential (Variabila "a14") (Conjunctie (Existential (Variabila "b1_14") (Predicat "apartine" [Variabila "a14", Variabila "b1_14"])) (Conjunctie (Existential
  (Variabila "u14") (Predicat "apartine" [Variabila "u14", Variabila "a14"])) (Universal (Variabila "x14") (Implicatie (Predicat "apartine" [Variabila "x14", Variabila "a14"])
  (Existential (Variabila "y14") (Conjunctie (Predicat "apartine" [Variabila "y14", Variabila "a14"]) (Conjunctie (Universal (Variabila "k1_14") (Implicatie (Predicat "apartine"
  [Variabila "k1_14", Variabila "x14"]) (Predicat "apartine" [Variabila "k1_14", Variabila "y14"]))) (Negatie (Conjunctie (Universal (Variabila "a1_14") (Echivalenta (Predicat
  "apartine" [Variabila "a1_14", Variabila "x14"]) (Predicat "apartine" [Variabila "a1_14", Variabila "y14"]))) (Universal (Variabila "a2_14") (Echivalenta (Predicat "apartine"
  [Variabila "x14", Variabila "a2_14"]) (Predicat "apartine" [Variabila "y14", Variabila "a2_14"]))))))))))))

axioma_alegerii_globale :: Formula
axioma_alegerii_globale = Existential (Variabila "f15") (Conjunctie (Conjunctie (Universal (Variabila "h1_15") (Implicatie (Predicat "apartine" [Variabila "h1_15", Variabila
  "f15"]) (Existential (Variabila "h2_15") (Existential (Variabila "h3_15") (Existential (Variabila "e1_15") (Existential (Variabila "e2_15") (Conjunctie (Conjunctie (Universal
  (Variabila "c1_15") (Echivalenta (Predicat "apartine" [Variabila "c1_15", Variabila "e1_15"]) (Conjunctie (Universal (Variabila "a1_15") (Echivalenta (Predicat "apartine"
  [Variabila "a1_15", Variabila "c1_15"]) (Predicat "apartine" [Variabila "a1_15", Variabila "h2_15"]))) (Universal (Variabila "a2_15") (Echivalenta (Predicat "apartine" [Variabila
  "c1_15", Variabila "a2_15"]) (Predicat "apartine" [Variabila "h2_15", Variabila "a2_15"])))))) (Universal (Variabila "d1_15") (Echivalenta (Predicat "apartine" [Variabila
  "d1_15", Variabila "e2_15"]) (Disjunctie (Conjunctie (Universal (Variabila "a3_15") (Echivalenta (Predicat "apartine" [Variabila "a3_15", Variabila "d1_15"]) (Predicat "apartine"
  [Variabila "a3_15", Variabila "h2_15"]))) (Universal (Variabila "a4_15") (Echivalenta (Predicat "apartine" [Variabila "d1_15", Variabila "a4_15"]) (Predicat "apartine" [Variabila
  "h2_15", Variabila "a4_15"])))) (Conjunctie (Universal (Variabila "a5_15") (Echivalenta (Predicat "apartine" [Variabila "a5_15", Variabila "d1_15"]) (Predicat "apartine"
  [Variabila "a5_15", Variabila "h3_15"]))) (Universal (Variabila "a6_15") (Echivalenta (Predicat "apartine" [Variabila "d1_15", Variabila "a6_15"]) (Predicat "apartine" [Variabila
  "h3_15", Variabila "a6_15"])))))))) (Universal (Variabila "d2_15") (Echivalenta (Predicat "apartine" [Variabila "d2_15", Variabila "h1_15"]) (Disjunctie (Conjunctie (Universal
  (Variabila "a7_15") (Echivalenta (Predicat "apartine" [Variabila "a7_15", Variabila "d2_15"]) (Predicat "apartine" [Variabila "a7_15", Variabila "e1_15"]))) (Universal (Variabila
  "a8_15") (Echivalenta (Predicat "apartine" [Variabila "d2_15", Variabila "a8_15"]) (Predicat "apartine" [Variabila "e1_15", Variabila "a8_15"])))) (Conjunctie (Universal
  (Variabila "a9_15") (Echivalenta (Predicat "apartine" [Variabila "a9_15", Variabila "d2_15"]) (Predicat "apartine" [Variabila "a9_15", Variabila "e2_15"]))) (Universal (Variabila
  "a10_15") (Echivalenta (Predicat "apartine" [Variabila "d2_15", Variabila "a10_15"]) (Predicat "apartine" [Variabila "e2_15", Variabila "a10_15"])))))))))))))) (Universal
  (Variabila "i1_15") (Universal (Variabila "i2_15") (Universal (Variabila "i3_15") (Implicatie (Conjunctie (Existential (Variabila "i4_15") (Conjunctie (Existential (Variabila
  "e3_15") (Existential (Variabila "e4_15") (Conjunctie (Conjunctie (Universal (Variabila "c2_15") (Echivalenta (Predicat "apartine" [Variabila "c2_15", Variabila "e3_15"])
  (Conjunctie (Universal (Variabila "a11_15") (Echivalenta (Predicat "apartine" [Variabila "a11_15", Variabila "c2_15"]) (Predicat "apartine" [Variabila "a11_15", Variabila
  "i1_15"]))) (Universal (Variabila "a12_15") (Echivalenta (Predicat "apartine" [Variabila "c2_15", Variabila "a12_15"]) (Predicat "apartine" [Variabila "i1_15", Variabila
  "a12_15"])))))) (Universal (Variabila "d3_15") (Echivalenta (Predicat "apartine" [Variabila "d3_15", Variabila "e4_15"]) (Disjunctie (Conjunctie (Universal (Variabila "a13_15")
  (Echivalenta (Predicat "apartine" [Variabila "a13_15", Variabila "d3_15"]) (Predicat "apartine" [Variabila "a13_15", Variabila "i1_15"]))) (Universal (Variabila "a14_15")
  (Echivalenta (Predicat "apartine" [Variabila "d3_15", Variabila "a14_15"]) (Predicat "apartine" [Variabila "i1_15", Variabila "a14_15"])))) (Conjunctie (Universal (Variabila
  "a15_15") (Echivalenta (Predicat "apartine" [Variabila "a15_15", Variabila "d3_15"]) (Predicat "apartine" [Variabila "a15_15", Variabila "i2_15"]))) (Universal (Variabila
  "a16_15") (Echivalenta (Predicat "apartine" [Variabila "d3_15", Variabila "a16_15"]) (Predicat "apartine" [Variabila "i2_15", Variabila "a16_15"])))))))) (Universal (Variabila
  "d4_15") (Echivalenta (Predicat "apartine" [Variabila "d4_15", Variabila "i4_15"]) (Disjunctie (Conjunctie (Universal (Variabila "a17_15") (Echivalenta (Predicat "apartine"
  [Variabila "a17_15", Variabila "d4_15"]) (Predicat "apartine" [Variabila "a17_15", Variabila "e3_15"]))) (Universal (Variabila "a18_15") (Echivalenta (Predicat "apartine"
  [Variabila "d4_15", Variabila "a18_15"]) (Predicat "apartine" [Variabila "e3_15", Variabila "a18_15"])))) (Conjunctie (Universal (Variabila "a19_15") (Echivalenta (Predicat
  "apartine" [Variabila "a19_15", Variabila "d4_15"]) (Predicat "apartine" [Variabila "a19_15", Variabila "e4_15"]))) (Universal (Variabila "a20_15") (Echivalenta (Predicat
  "apartine" [Variabila "d4_15", Variabila "a20_15"]) (Predicat "apartine" [Variabila "e4_15", Variabila "a20_15"])))))))))) (Predicat "apartine" [Variabila "i4_15", Variabila
  "f15"]))) (Existential (Variabila "i5_15") (Conjunctie (Existential (Variabila "e5_15") (Existential (Variabila "e6_15") (Conjunctie (Conjunctie (Universal (Variabila "c3_15")
  (Echivalenta (Predicat "apartine" [Variabila "c3_15", Variabila "e5_15"]) (Conjunctie (Universal (Variabila "a21_15") (Echivalenta (Predicat "apartine" [Variabila "a21_15",
  Variabila "c3_15"]) (Predicat "apartine" [Variabila "a21_15", Variabila "i1_15"]))) (Universal (Variabila "a22_15") (Echivalenta (Predicat "apartine" [Variabila "c3_15",
  Variabila "a22_15"]) (Predicat "apartine" [Variabila "i1_15", Variabila "a22_15"])))))) (Universal (Variabila "d5_15") (Echivalenta (Predicat "apartine" [Variabila "d5_15",
  Variabila "e6_15"]) (Disjunctie (Conjunctie (Universal (Variabila "a23_15") (Echivalenta (Predicat "apartine" [Variabila "a23_15", Variabila "d5_15"]) (Predicat "apartine"
  [Variabila "a23_15", Variabila "i1_15"]))) (Universal (Variabila "a24_15") (Echivalenta (Predicat "apartine" [Variabila "d5_15", Variabila "a24_15"]) (Predicat "apartine"
  [Variabila "i1_15", Variabila "a24_15"])))) (Conjunctie (Universal (Variabila "a25_15") (Echivalenta (Predicat "apartine" [Variabila "a25_15", Variabila "d5_15"]) (Predicat
  "apartine" [Variabila "a25_15", Variabila "i3_15"]))) (Universal (Variabila "a26_15") (Echivalenta (Predicat "apartine" [Variabila "d5_15", Variabila "a26_15"]) (Predicat
  "apartine" [Variabila "i3_15", Variabila "a26_15"])))))))) (Universal (Variabila "d6_15") (Echivalenta (Predicat "apartine" [Variabila "d6_15", Variabila "i5_15"]) (Disjunctie
  (Conjunctie (Universal (Variabila "a27_15") (Echivalenta (Predicat "apartine" [Variabila "a27_15", Variabila "d6_15"]) (Predicat "apartine" [Variabila "a27_15", Variabila
  "e5_15"]))) (Universal (Variabila "a28_15") (Echivalenta (Predicat "apartine" [Variabila "d6_15", Variabila "a28_15"]) (Predicat "apartine" [Variabila "e5_15", Variabila
  "a28_15"])))) (Conjunctie (Universal (Variabila "a29_15") (Echivalenta (Predicat "apartine" [Variabila "a29_15", Variabila "d6_15"]) (Predicat "apartine" [Variabila "a29_15",
  Variabila "e6_15"]))) (Universal (Variabila "a30_15") (Echivalenta (Predicat "apartine" [Variabila "d6_15", Variabila "a30_15"]) (Predicat "apartine" [Variabila "e6_15",
  Variabila "a30_15"])))))))))) (Predicat "apartine" [Variabila "i5_15", Variabila "f15"])))) (Conjunctie (Universal (Variabila "a31_15") (Echivalenta (Predicat "apartine"
  [Variabila "a31_15", Variabila "i2_15"]) (Predicat "apartine" [Variabila "a31_15", Variabila "i3_15"]))) (Universal (Variabila "a32_15") (Echivalenta (Predicat "apartine"
  [Variabila "i2_15", Variabila "a32_15"]) (Predicat "apartine" [Variabila "i3_15", Variabila "a32_15"]))))))))) (Universal (Variabila "x15") (Implicatie (Conjunctie (Existential
  (Variabila "b1_15") (Predicat "apartine" [Variabila "x15", Variabila "b1_15"])) (Existential (Variabila "y15") (Predicat "apartine" [Variabila "y15", Variabila "x15"])))
  (Existential (Variabila "z15") (Conjunctie (Predicat "apartine" [Variabila "z15", Variabila "x15"]) (Existential (Variabila "p15") (Conjunctie (Existential (Variabila "e7_15")
  (Existential (Variabila "e8_15") (Conjunctie (Conjunctie (Universal (Variabila "c4_15") (Echivalenta (Predicat "apartine" [Variabila "c4_15", Variabila "e7_15"]) (Conjunctie
  (Universal (Variabila "a33_15") (Echivalenta (Predicat "apartine" [Variabila "a33_15", Variabila "c4_15"]) (Predicat "apartine" [Variabila "a33_15", Variabila "x15"])))
  (Universal (Variabila "a34_15") (Echivalenta (Predicat "apartine" [Variabila "c4_15", Variabila "a34_15"]) (Predicat "apartine" [Variabila "x15", Variabila "a34_15"]))))))
  (Universal (Variabila "d7_15") (Echivalenta (Predicat "apartine" [Variabila "d7_15", Variabila "e8_15"]) (Disjunctie (Conjunctie (Universal (Variabila "a35_15") (Echivalenta
  (Predicat "apartine" [Variabila "a35_15", Variabila "d7_15"]) (Predicat "apartine" [Variabila "a35_15", Variabila "x15"]))) (Universal (Variabila "a36_15") (Echivalenta (Predicat
  "apartine" [Variabila "d7_15", Variabila "a36_15"]) (Predicat "apartine" [Variabila "x15", Variabila "a36_15"])))) (Conjunctie (Universal (Variabila "a37_15") (Echivalenta
  (Predicat "apartine" [Variabila "a37_15", Variabila "d7_15"]) (Predicat "apartine" [Variabila "a37_15", Variabila "z15"]))) (Universal (Variabila "a38_15") (Echivalenta (Predicat
  "apartine" [Variabila "d7_15", Variabila "a38_15"]) (Predicat "apartine" [Variabila "z15", Variabila "a38_15"])))))))) (Universal (Variabila "d8_15") (Echivalenta (Predicat
  "apartine" [Variabila "d8_15", Variabila "p15"]) (Disjunctie (Conjunctie (Universal (Variabila "a39_15") (Echivalenta (Predicat "apartine" [Variabila "a39_15", Variabila
  "d8_15"]) (Predicat "apartine" [Variabila "a39_15", Variabila "e7_15"]))) (Universal (Variabila "a40_15") (Echivalenta (Predicat "apartine" [Variabila "d8_15", Variabila
  "a40_15"]) (Predicat "apartine" [Variabila "e7_15", Variabila "a40_15"])))) (Conjunctie (Universal (Variabila "a41_15") (Echivalenta (Predicat "apartine" [Variabila "a41_15",
  Variabila "d8_15"]) (Predicat "apartine" [Variabila "a41_15", Variabila "e8_15"]))) (Universal (Variabila "a42_15") (Echivalenta (Predicat "apartine" [Variabila "d8_15",
  Variabila "a42_15"]) (Predicat "apartine" [Variabila "e8_15", Variabila "a42_15"])))))))))) (Predicat "apartine" [Variabila "p15", Variabila "f15"]))))))))

axiome_nbg :: [Formula]
axiome_nbg = [ axioma_extensionalitatii , axioma_perechii , axioma_apartenentei , axioma_intersectiei , axioma_complementului , axioma_domeniului , axioma_produsului ,
  axioma_permutarii_circulare , axioma_transpozitiei , axioma_fundatiei , axioma_inlocuirii , axioma_reuniunii , axioma_multimii_putere , axioma_infinitului ,
  axioma_alegerii_globale ]

teorie_nbg :: [Formula]
teorie_nbg = axiome_nbg
