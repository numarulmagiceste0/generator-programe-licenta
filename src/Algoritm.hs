{-# OPTIONS_GHC -Wno-unrecognised-pragmas #-}
{-# HLINT ignore "Use camelCase" #-}
{-# HLINT ignore "Use foldr" #-}
{-# HLINT ignore "Eta reduce" #-}
{-# HLINT ignore "Use null" #-}
{-# OPTIONS_GHC -Wno-overlapping-patterns #-}
{-# HLINT ignore "Use foldl" #-}

module Algoritm where

import qualified Data.Set as Set

-- Functii logice utile

primul_element :: [a] -> a
primul_element (cap:_) = cap

aplica_functie_pe_lista :: (a -> b) -> [a] -> [b]
aplica_functie_pe_lista _ []                 = []
aplica_functie_pe_lista functie (cap:coada) = functie cap : aplica_functie_pe_lista functie coada

este_element :: Eq a => a -> [a] -> Bool
este_element _ [] = False
este_element element (cap:coada)
  | element == cap = True
  | otherwise = este_element element coada

elimina_duplicate :: Ord a => [a] -> [a]
elimina_duplicate lista = Set.toList (Set.fromList lista)

reuniune :: Ord a => [a] -> [a] -> [a]
reuniune prima_lista a_doua_lista = Set.toList (Set.union (Set.fromList prima_lista) (Set.fromList a_doua_lista))

diferenta :: Ord a => [a] -> [a] -> [a]
diferenta prima_lista a_doua_lista = Set.toList (Set.difference (Set.fromList prima_lista) (Set.fromList a_doua_lista))

-- Termenii si formulele logice

data Termen
  = Variabila String
  | Functie String [Termen]
  deriving (Eq, Ord, Show)

data Formula
  = Contradictie
  | Tautologie
  | Predicat String [Termen]
  | Negatie Formula
  | Conjunctie Formula Formula
  | Disjunctie Formula Formula
  | Implicatie Formula Formula
  | Echivalenta Formula Formula
  | Universal Termen Formula
  | Existential Termen Formula
  deriving (Eq, Ord, Show)

type Clauza = Set.Set Formula
type Ipoteza = Set.Set Clauza
type Componenta = Set.Set Formula
type Conjectura = Set.Set Componenta

-- Simplificarea formulelor logice si FNN

simplifica_pereche :: Formula -> Formula
simplifica_pereche (Negatie Contradictie)                      = Tautologie
simplifica_pereche (Negatie Tautologie)                        = Contradictie
simplifica_pereche (Negatie (Negatie formula))                 = formula
simplifica_pereche (Conjunctie _ Contradictie)                 = Contradictie
simplifica_pereche (Conjunctie Contradictie _)                 = Contradictie
simplifica_pereche (Disjunctie formula Contradictie)           = formula
simplifica_pereche (Disjunctie Contradictie formula)           = formula
simplifica_pereche (Disjunctie _ Tautologie)                   = Tautologie
simplifica_pereche (Disjunctie Tautologie _)                   = Tautologie
simplifica_pereche (Implicatie Contradictie _)                 = Tautologie
simplifica_pereche (Implicatie _ Tautologie)                   = Tautologie
simplifica_pereche (Implicatie Tautologie formula)             = formula
simplifica_pereche (Implicatie formula Contradictie)           = Negatie formula
simplifica_pereche (Echivalenta formula Tautologie)            = formula
simplifica_pereche (Echivalenta Tautologie formula)            = formula
simplifica_pereche (Echivalenta formula Contradictie)          = Negatie formula
simplifica_pereche (Echivalenta Contradictie formula)          = Negatie formula
simplifica_pereche formula                                     = formula

simplifica :: Formula -> Formula
simplifica (Negatie formula)                               = simplifica_pereche (Negatie (simplifica formula))
simplifica (Conjunctie formula_stanga formula_dreapta)     = simplifica_pereche (Conjunctie (simplifica formula_stanga) (simplifica formula_dreapta))
simplifica (Disjunctie formula_stanga formula_dreapta)     = simplifica_pereche (Disjunctie (simplifica formula_stanga) (simplifica formula_dreapta))
simplifica (Implicatie premisa concluzie)                  = simplifica_pereche (Implicatie (simplifica premisa) (simplifica concluzie))
simplifica (Echivalenta formula_stanga formula_dreapta)    = simplifica_pereche (Echivalenta (simplifica formula_stanga) (simplifica formula_dreapta))
simplifica (Universal nume_variabila formula)              = simplifica_pereche (Universal nume_variabila (simplifica formula))
simplifica (Existential nume_variabila formula)            = simplifica_pereche (Existential nume_variabila (simplifica formula))
simplifica formula                                         = formula

elimina_implicatii_si_echivalente :: Formula -> Formula
elimina_implicatii_si_echivalente (Implicatie formula_stanga formula_dreapta)   = Disjunctie (Negatie (elimina_implicatii_si_echivalente formula_stanga)) (elimina_implicatii_si_echivalente formula_dreapta)
elimina_implicatii_si_echivalente (Echivalenta formula_stanga formula_dreapta)  = elimina_implicatii_si_echivalente (Conjunctie (Implicatie formula_stanga formula_dreapta) (Implicatie formula_dreapta formula_stanga))
elimina_implicatii_si_echivalente (Negatie formula_interioara)                  = Negatie (elimina_implicatii_si_echivalente formula_interioara)
elimina_implicatii_si_echivalente (Conjunctie formula_stanga formula_dreapta)   = Conjunctie (elimina_implicatii_si_echivalente formula_stanga) (elimina_implicatii_si_echivalente formula_dreapta)
elimina_implicatii_si_echivalente (Disjunctie formula_stanga formula_dreapta)   = Disjunctie (elimina_implicatii_si_echivalente formula_stanga) (elimina_implicatii_si_echivalente formula_dreapta)
elimina_implicatii_si_echivalente (Universal variabila formula_interioara)      = Universal variabila (elimina_implicatii_si_echivalente formula_interioara)
elimina_implicatii_si_echivalente (Existential variabila formula_interioara)    = Existential variabila (elimina_implicatii_si_echivalente formula_interioara)
elimina_implicatii_si_echivalente formula                                       = formula

elimina_negatiile :: Formula -> Formula
elimina_negatiile (Negatie (Negatie formula))                               = elimina_negatiile formula
elimina_negatiile (Negatie (Conjunctie formula_stanga formula_dreapta))     = Disjunctie (elimina_negatiile (Negatie formula_stanga)) (elimina_negatiile (Negatie formula_dreapta))
elimina_negatiile (Negatie (Disjunctie formula_stanga formula_dreapta))     = Conjunctie (elimina_negatiile (Negatie formula_stanga)) (elimina_negatiile (Negatie formula_dreapta))
elimina_negatiile (Negatie (Implicatie formula_stanga formula_dreapta))     = Conjunctie (elimina_negatiile formula_stanga) (elimina_negatiile (Negatie formula_dreapta))
elimina_negatiile (Negatie (Echivalenta formula_stanga formula_dreapta))    = Disjunctie (Conjunctie (elimina_negatiile formula_stanga) (elimina_negatiile (Negatie formula_dreapta))) (Conjunctie (elimina_negatiile (Negatie formula_stanga)) (elimina_negatiile formula_dreapta))
elimina_negatiile (Negatie (Universal variabila formula))                   = Existential variabila (elimina_negatiile (Negatie formula))
elimina_negatiile (Negatie (Existential variabila formula))                 = Universal variabila (elimina_negatiile (Negatie formula))
elimina_negatiile (Conjunctie formula_stanga formula_dreapta)               = Conjunctie (elimina_negatiile formula_stanga) (elimina_negatiile formula_dreapta)
elimina_negatiile (Disjunctie formula_stanga formula_dreapta)               = Disjunctie (elimina_negatiile formula_stanga) (elimina_negatiile formula_dreapta)
elimina_negatiile (Implicatie formula_stanga formula_dreapta)               = Disjunctie (elimina_negatiile (Negatie formula_stanga)) (elimina_negatiile formula_dreapta)
elimina_negatiile (Echivalenta formula_stanga formula_dreapta)              = Disjunctie (Conjunctie (elimina_negatiile formula_stanga) (elimina_negatiile (Negatie formula_dreapta))) (Conjunctie (elimina_negatiile (Negatie formula_stanga)) (elimina_negatiile formula_dreapta))
elimina_negatiile (Universal variabila formula)                             = Universal variabila (elimina_negatiile formula)
elimina_negatiile (Existential variabila formula)                           = Existential variabila (elimina_negatiile formula)
elimina_negatiile formula                                                   = formula

forma_normala_negatii :: Formula -> Formula
forma_normala_negatii formula = elimina_negatiile (elimina_implicatii_si_echivalente (simplifica formula))

--Alfa-conversia

lista_variabile_legate_formula :: Formula -> [Termen]
lista_variabile_legate_formula Contradictie = []
lista_variabile_legate_formula Tautologie = []
lista_variabile_legate_formula (Predicat _ termenii_predicatului) = []
lista_variabile_legate_formula (Negatie formula) = lista_variabile_legate_formula formula
lista_variabile_legate_formula (Conjunctie formula_stanga formula_dreapta) = reuniune (lista_variabile_legate_formula formula_stanga) (lista_variabile_legate_formula formula_dreapta)
lista_variabile_legate_formula (Disjunctie formula_stanga formula_dreapta) = reuniune (lista_variabile_legate_formula formula_stanga) (lista_variabile_legate_formula formula_dreapta)
lista_variabile_legate_formula (Implicatie formula_stanga formula_dreapta) = reuniune (lista_variabile_legate_formula formula_stanga) (lista_variabile_legate_formula formula_dreapta)
lista_variabile_legate_formula (Echivalenta formula_stanga formula_dreapta) = reuniune (lista_variabile_legate_formula formula_stanga) (lista_variabile_legate_formula formula_dreapta)
lista_variabile_legate_formula (Universal variabila formula) = elimina_duplicate (variabila : lista_variabile_legate_formula formula)
lista_variabile_legate_formula (Existential variabila formula) = elimina_duplicate (variabila : lista_variabile_legate_formula formula)
lista_variabile_legate_formula _ = []

redenumeste_variabila_relativ_la_o_lista :: [Termen] -> Termen -> Termen
redenumeste_variabila_relativ_la_o_lista lista_variabile_interzise (Variabila variabila)
  | este_element (Variabila variabila) lista_variabile_interzise =
      cauta_nume_liber lista_variabile_interzise variabila 1
  | otherwise = Variabila variabila
  where
    cauta_nume_liber lista nume_baza numar
      | este_element (Variabila (nume_baza ++ "_" ++ show numar)) lista = cauta_nume_liber lista nume_baza (numar + 1)
      | otherwise = Variabila (nume_baza ++ "_" ++ show numar)
redenumeste_variabila_relativ_la_o_lista _ termen = termen

inlocuieste_variabila_in_termen :: Termen -> Termen -> Termen -> Termen
inlocuieste_variabila_in_termen variabila_veche variabila_noua (Variabila variabila)
  | Variabila variabila == variabila_veche = variabila_noua
  | otherwise = Variabila variabila
inlocuieste_variabila_in_termen variabila_veche variabila_noua (Functie numele_functiei termenii_functiei) =
  Functie numele_functiei (aplica_functie_pe_lista (inlocuieste_variabila_in_termen variabila_veche variabila_noua) termenii_functiei)

inlocuieste_variabila_in_formula :: Termen -> Termen -> Formula -> Formula
inlocuieste_variabila_in_formula _ _ Contradictie = Contradictie
inlocuieste_variabila_in_formula _ _ Tautologie = Tautologie
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Predicat numele_predicatului termenii_predicatului) =
  Predicat numele_predicatului (aplica_functie_pe_lista (inlocuieste_variabila_in_termen variabila_veche variabila_noua) termenii_predicatului)
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Negatie formula) =
  Negatie (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula)
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Conjunctie formula_stanga formula_dreapta) =
  Conjunctie (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_stanga) (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_dreapta)
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Disjunctie formula_stanga formula_dreapta) =
  Disjunctie (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_stanga) (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_dreapta)
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Implicatie formula_stanga formula_dreapta) =
  Implicatie (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_stanga) (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_dreapta)
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Echivalenta formula_stanga formula_dreapta) =
  Echivalenta (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_stanga) (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula_dreapta)
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Universal variabila formula)
  | variabila == variabila_veche = Universal variabila_noua (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula)
  | otherwise = Universal variabila (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula)
inlocuieste_variabila_in_formula variabila_veche variabila_noua (Existential variabila formula)
  | variabila == variabila_veche = Existential variabila_noua (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula)
  | otherwise = Existential variabila (inlocuieste_variabila_in_formula variabila_veche variabila_noua formula)
inlocuieste_variabila_in_formula _ _ formula = formula

alfa_conversie_formula :: Formula -> [Termen] -> Formula
alfa_conversie_formula Contradictie _ = Contradictie
alfa_conversie_formula Tautologie _ = Tautologie
alfa_conversie_formula (Predicat numele_predicatului termenii_predicatului) _ = Predicat numele_predicatului termenii_predicatului
alfa_conversie_formula (Negatie formula) lista_variabile_interzise = Negatie (alfa_conversie_formula formula lista_variabile_interzise)
alfa_conversie_formula (Conjunctie stanga dreapta) lista_variabile_interzise = Conjunctie stanga_convertita dreapta_convertita
  where
    stanga_convertita = alfa_conversie_formula stanga lista_variabile_interzise
    variabile_stanga = lista_variabile_legate_formula stanga_convertita
    lista_actualizata = reuniune lista_variabile_interzise variabile_stanga
    dreapta_convertita = alfa_conversie_formula dreapta lista_actualizata
alfa_conversie_formula (Disjunctie stanga dreapta) lista_variabile_interzise = Disjunctie stanga_convertita dreapta_convertita
  where
    stanga_convertita = alfa_conversie_formula stanga lista_variabile_interzise
    variabile_stanga = lista_variabile_legate_formula stanga_convertita
    lista_actualizata = reuniune lista_variabile_interzise variabile_stanga
    dreapta_convertita = alfa_conversie_formula dreapta lista_actualizata
alfa_conversie_formula (Implicatie stanga dreapta) lista_variabile_interzise = Implicatie stanga_convertita dreapta_convertita
  where
    stanga_convertita = alfa_conversie_formula stanga lista_variabile_interzise
    variabile_stanga = lista_variabile_legate_formula stanga_convertita
    lista_actualizata = reuniune lista_variabile_interzise variabile_stanga
    dreapta_convertita = alfa_conversie_formula dreapta lista_actualizata
alfa_conversie_formula (Echivalenta stanga dreapta) lista_variabile_interzise = Echivalenta stanga_convertita dreapta_convertita
  where
    stanga_convertita = alfa_conversie_formula stanga lista_variabile_interzise
    variabile_stanga = lista_variabile_legate_formula stanga_convertita
    lista_actualizata = reuniune lista_variabile_interzise variabile_stanga
    dreapta_convertita = alfa_conversie_formula dreapta lista_actualizata
alfa_conversie_formula (Universal variabila formula) lista_variabile_interzise = Universal variabila_noua formula_convertita
  where
    variabile_legate_formula = lista_variabile_legate_formula formula
    variabile_interzise_actualizate = reuniune lista_variabile_interzise (diferenta variabile_legate_formula [variabila])
    variabila_noua = redenumeste_variabila_relativ_la_o_lista variabile_interzise_actualizate variabila
    formula_cu_variabila_inlocuita = inlocuieste_variabila_in_formula variabila variabila_noua formula
    lista_pentru_formula_interioara = reuniune lista_variabile_interzise [variabila_noua]
    formula_convertita = alfa_conversie_formula formula_cu_variabila_inlocuita lista_pentru_formula_interioara
alfa_conversie_formula (Existential variabila formula) lista_variabile_interzise = Existential variabila_noua formula_convertita
  where
    variabile_legate_formula = lista_variabile_legate_formula formula
    variabile_interzise_actualizate = reuniune lista_variabile_interzise (diferenta variabile_legate_formula [variabila])
    variabila_noua = redenumeste_variabila_relativ_la_o_lista variabile_interzise_actualizate variabila
    formula_cu_variabila_inlocuita = inlocuieste_variabila_in_formula variabila variabila_noua formula
    lista_pentru_formula_interioara = reuniune lista_variabile_interzise [variabila_noua]
    formula_convertita = alfa_conversie_formula formula_cu_variabila_inlocuita lista_pentru_formula_interioara
alfa_conversie_formula formula _ = formula

alfa_conversie :: Formula -> Formula
alfa_conversie formula = alfa_conversie_formula formula []

--Forma prenex

mutare_cuantificatori :: Formula -> Formula
mutare_cuantificatori (Negatie (Universal variabila formula)) = Existential variabila (mutare_cuantificatori (Negatie formula))
mutare_cuantificatori (Negatie (Existential variabila formula)) = Universal variabila (mutare_cuantificatori (Negatie formula))
mutare_cuantificatori (Conjunctie (Universal variabila formula_stanga) formula_dreapta) = Universal variabila (mutare_cuantificatori (Conjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Conjunctie (Existential variabila formula_stanga) formula_dreapta) = Existential variabila (mutare_cuantificatori (Conjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Conjunctie formula_stanga (Universal variabila formula_dreapta)) = Universal variabila (mutare_cuantificatori (Conjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Conjunctie formula_stanga (Existential variabila formula_dreapta)) = Existential variabila (mutare_cuantificatori (Conjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Disjunctie (Universal variabila formula_stanga) formula_dreapta) = Universal variabila (mutare_cuantificatori (Disjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Disjunctie (Existential variabila formula_stanga) formula_dreapta) = Existential variabila (mutare_cuantificatori (Disjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Disjunctie formula_stanga (Universal variabila formula_dreapta)) = Universal variabila (mutare_cuantificatori (Disjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Disjunctie formula_stanga (Existential variabila formula_dreapta)) = Existential variabila (mutare_cuantificatori (Disjunctie formula_stanga formula_dreapta))
mutare_cuantificatori (Implicatie (Universal variabila formula_stanga) formula_dreapta) = Existential variabila (mutare_cuantificatori (Implicatie formula_stanga formula_dreapta))
mutare_cuantificatori (Implicatie (Existential variabila formula_stanga) formula_dreapta) = Universal variabila (mutare_cuantificatori (Implicatie formula_stanga formula_dreapta))
mutare_cuantificatori (Implicatie formula_stanga (Universal variabila formula_dreapta)) = Universal variabila (mutare_cuantificatori (Implicatie formula_stanga formula_dreapta))
mutare_cuantificatori (Implicatie formula_stanga (Existential variabila formula_dreapta)) = Existential variabila (mutare_cuantificatori (Implicatie formula_stanga formula_dreapta))
mutare_cuantificatori (Echivalenta (Universal variabila formula_stanga) formula_dreapta) = Universal variabila (mutare_cuantificatori (Echivalenta formula_stanga formula_dreapta))
mutare_cuantificatori (Echivalenta (Existential variabila formula_stanga) formula_dreapta) = Existential variabila (mutare_cuantificatori (Echivalenta formula_stanga formula_dreapta))
mutare_cuantificatori (Echivalenta formula_stanga (Universal variabila formula_dreapta)) = Universal variabila (mutare_cuantificatori (Echivalenta formula_stanga formula_dreapta))
mutare_cuantificatori (Echivalenta formula_stanga (Existential variabila formula_dreapta)) = Existential variabila (mutare_cuantificatori (Echivalenta formula_stanga formula_dreapta))
mutare_cuantificatori (Universal variabila formula) = Universal variabila (mutare_cuantificatori formula)
mutare_cuantificatori (Existential variabila formula) = Existential variabila (mutare_cuantificatori formula)
mutare_cuantificatori (Conjunctie formula_stanga formula_dreapta) = Conjunctie (mutare_cuantificatori formula_stanga) (mutare_cuantificatori formula_dreapta)
mutare_cuantificatori (Disjunctie formula_stanga formula_dreapta) = Disjunctie (mutare_cuantificatori formula_stanga) (mutare_cuantificatori formula_dreapta)
mutare_cuantificatori (Negatie formula) = Negatie (mutare_cuantificatori formula)
mutare_cuantificatori formula = formula

mutare_toti_cuantificatorii :: Formula -> Formula
mutare_toti_cuantificatorii formula
  | formula_mutata == formula = formula
  | otherwise = mutare_toti_cuantificatorii formula_mutata where formula_mutata = mutare_cuantificatori formula

forma_prenex :: Formula -> Formula
forma_prenex formula = mutare_toti_cuantificatorii (alfa_conversie (forma_normala_negatii formula))

--Skolemizarea

skolemizeaza_termen :: [Termen] -> Termen -> Termen
skolemizeaza_termen lista_universale (Variabila variabila) = Functie variabila lista_universale
skolemizeaza_termen _ altceva = altceva

skolemizeaza_formula :: [Termen] -> Formula -> Formula
skolemizeaza_formula lista_universale (Universal variabila formula) = Universal variabila (skolemizeaza_formula (reuniune lista_universale [variabila]) formula)
skolemizeaza_formula lista_universale (Existential variabila formula) =
  skolemizeaza_formula lista_universale (inlocuieste_variabila_in_formula variabila (skolemizeaza_termen lista_universale variabila) formula)
skolemizeaza_formula lista_universale (Negatie formula) = Negatie (skolemizeaza_formula lista_universale formula)
skolemizeaza_formula lista_universale (Conjunctie formula_stanga formula_dreapta) = Conjunctie (skolemizeaza_formula lista_universale formula_stanga) (skolemizeaza_formula lista_universale formula_dreapta)
skolemizeaza_formula lista_universale (Disjunctie formula_stanga formula_dreapta) = Disjunctie (skolemizeaza_formula lista_universale formula_stanga) (skolemizeaza_formula lista_universale formula_dreapta)
skolemizeaza_formula lista_universale (Implicatie formula_stanga formula_dreapta) = Implicatie (skolemizeaza_formula lista_universale formula_stanga) (skolemizeaza_formula lista_universale formula_dreapta)
skolemizeaza_formula lista_universale (Echivalenta formula_stanga formula_dreapta) = Echivalenta (skolemizeaza_formula lista_universale formula_stanga) (skolemizeaza_formula lista_universale formula_dreapta)
skolemizeaza_formula _ formula = formula

elimina_cuantificatori_universali :: Formula -> Formula
elimina_cuantificatori_universali (Universal _ formula) = elimina_cuantificatori_universali formula
elimina_cuantificatori_universali (Existential variabila formula) = Existential variabila (elimina_cuantificatori_universali formula)
elimina_cuantificatori_universali (Negatie formula) = Negatie (elimina_cuantificatori_universali formula)
elimina_cuantificatori_universali (Conjunctie formula_stanga formula_dreapta) = Conjunctie (elimina_cuantificatori_universali formula_stanga) (elimina_cuantificatori_universali formula_dreapta)
elimina_cuantificatori_universali (Disjunctie formula_stanga formula_dreapta) = Disjunctie (elimina_cuantificatori_universali formula_stanga) (elimina_cuantificatori_universali formula_dreapta)
elimina_cuantificatori_universali (Implicatie formula_stanga formula_dreapta) = Implicatie (elimina_cuantificatori_universali formula_stanga) (elimina_cuantificatori_universali formula_dreapta)
elimina_cuantificatori_universali (Echivalenta formula_stanga formula_dreapta) = Echivalenta (elimina_cuantificatori_universali formula_stanga) (elimina_cuantificatori_universali formula_dreapta)
elimina_cuantificatori_universali formula = formula

skolemizeaza :: Formula -> Formula
skolemizeaza formula = elimina_cuantificatori_universali (skolemizeaza_formula [] (forma_prenex formula))

--Eficientizarea

complementar_literal :: Formula -> Formula
complementar_literal (Negatie formula) = formula
complementar_literal formula = Negatie formula

este_clauza_tautologica :: Clauza -> Bool
este_clauza_tautologica clauza
  | Set.null clauza = False
  | Set.member (complementar_literal (Set.findMin clauza)) (Set.deleteMin clauza) = True
  | otherwise = este_clauza_tautologica (Set.deleteMin clauza)

este_trivial :: Clauza -> Bool
este_trivial clauza
  | Set.null clauza = False
  | este_clauza_tautologica clauza = True
  | otherwise = False

verifica_subset :: [Formula] -> Clauza -> Bool
verifica_subset [] _ = True
verifica_subset (primul_literal:restul_literalilor) clauza
  | Set.member primul_literal clauza = verifica_subset restul_literalilor clauza
  | otherwise = False

subsuma :: Clauza -> Clauza -> Bool
subsuma prima_clauza a_doua_clauza
  | Set.null prima_clauza && Set.null a_doua_clauza = True
  | Set.null prima_clauza = False
  | otherwise = verifica_subset (Set.toList prima_clauza) a_doua_clauza

verifica_subsumatoare :: Clauza -> [Clauza] -> Bool
verifica_subsumatoare _ [] = False
verifica_subsumatoare clauza (prima_clauza:restul_clauzelor)
  | subsuma prima_clauza clauza = True
  | otherwise = verifica_subsumatoare clauza restul_clauzelor

exista_subsumatoare :: Clauza -> Ipoteza -> Bool
exista_subsumatoare clauza ipoteza = verifica_subsumatoare clauza (Set.toList ipoteza)

sterge_clauze_subsumate_de_din_lista :: Clauza -> [Clauza] -> [Clauza]
sterge_clauze_subsumate_de_din_lista _ [] = []
sterge_clauze_subsumate_de_din_lista clauza (prima_clauza:restul_clauzelor)
  | subsuma clauza prima_clauza = sterge_clauze_subsumate_de_din_lista clauza restul_clauzelor
  | otherwise = prima_clauza : sterge_clauze_subsumate_de_din_lista clauza restul_clauzelor

sterge_clauze_subsumate_de :: Clauza -> Ipoteza -> Ipoteza
sterge_clauze_subsumate_de clauza ipoteza = Set.fromList (sterge_clauze_subsumate_de_din_lista clauza (Set.toList ipoteza))

adauga_clauza_fara_redundanta :: Clauza -> Ipoteza -> Ipoteza
adauga_clauza_fara_redundanta clauza ipoteza
  | este_trivial clauza = ipoteza
  | exista_subsumatoare clauza ipoteza = ipoteza
  | otherwise = Set.insert clauza (sterge_clauze_subsumate_de clauza ipoteza)

construieste_fara_redundante :: [Clauza] -> Ipoteza -> Ipoteza
construieste_fara_redundante [] ipoteza = ipoteza
construieste_fara_redundante (clauza:rest) ipoteza = construieste_fara_redundante rest (adauga_clauza_fara_redundanta clauza ipoteza)

elimina_redundante :: Ipoteza -> Ipoteza
elimina_redundante ipoteza = construieste_fara_redundante (Set.toList ipoteza) Set.empty

--Forma normala conjunctiva

curata_clauza_fnc :: Clauza -> Clauza
curata_clauza_fnc clauza = Set.delete Contradictie clauza

este_clauza_inutila_fnc :: Clauza -> Bool
este_clauza_inutila_fnc clauza
  | Set.member Tautologie clauza = True
  | este_clauza_tautologica (curata_clauza_fnc clauza) = True
  | otherwise = False

adauga_clauza_fnc :: Clauza -> Ipoteza -> Ipoteza
adauga_clauza_fnc clauza ipoteza
  | Set.member Set.empty ipoteza = Set.singleton Set.empty
  | este_clauza_inutila_fnc clauza = ipoteza
  | Set.null clauza_curata = Set.singleton Set.empty
  | exista_subsumatoare clauza_curata ipoteza = ipoteza
  | otherwise = Set.insert clauza_curata (sterge_clauze_subsumate_de clauza_curata ipoteza)
  where clauza_curata = curata_clauza_fnc clauza

adauga_lista_clauze_fnc :: [Clauza] -> Ipoteza -> Ipoteza
adauga_lista_clauze_fnc [] ipoteza = ipoteza
adauga_lista_clauze_fnc (clauza:restul_clauzelor) ipoteza
  | Set.member Set.empty ipoteza = Set.singleton Set.empty
  | otherwise = adauga_lista_clauze_fnc restul_clauzelor (adauga_clauza_fnc clauza ipoteza)

uneste_ipoteze_fnc :: Ipoteza -> Ipoteza -> Ipoteza
uneste_ipoteze_fnc prima_ipoteza a_doua_ipoteza
  | Set.member Set.empty prima_ipoteza = Set.singleton Set.empty
  | Set.member Set.empty a_doua_ipoteza = Set.singleton Set.empty
  | otherwise = adauga_lista_clauze_fnc (Set.toList a_doua_ipoteza) prima_ipoteza

disjunge_clauza_cu_lista :: Clauza -> [Clauza] -> Ipoteza -> Ipoteza
disjunge_clauza_cu_lista _ [] rezultat = rezultat
disjunge_clauza_cu_lista clauza (alta_clauza:restul_clauzelor) rezultat
  | Set.member Set.empty rezultat = Set.singleton Set.empty
  | otherwise = disjunge_clauza_cu_lista clauza restul_clauzelor (adauga_clauza_fnc (Set.union clauza alta_clauza) rezultat)

disjunge_lista_cu_ipoteza :: [Clauza] -> Ipoteza -> Ipoteza -> Ipoteza
disjunge_lista_cu_ipoteza [] _ rezultat = rezultat
disjunge_lista_cu_ipoteza (clauza:restul_clauzelor) ipoteza rezultat
  | Set.member Set.empty rezultat = Set.singleton Set.empty
  | otherwise = disjunge_lista_cu_ipoteza restul_clauzelor ipoteza (disjunge_clauza_cu_lista clauza (Set.toList ipoteza) rezultat)

disjunge_ipoteze_fnc :: Ipoteza -> Ipoteza -> Ipoteza
disjunge_ipoteze_fnc prima_ipoteza a_doua_ipoteza
  | Set.null prima_ipoteza = Set.empty
  | Set.null a_doua_ipoteza = Set.empty
  | Set.member Set.empty prima_ipoteza = a_doua_ipoteza
  | Set.member Set.empty a_doua_ipoteza = prima_ipoteza
  | otherwise = disjunge_lista_cu_ipoteza (Set.toList prima_ipoteza) a_doua_ipoteza Set.empty

extrage_clauze :: Formula -> Ipoteza
extrage_clauze Contradictie = Set.singleton Set.empty
extrage_clauze Tautologie = Set.empty
extrage_clauze (Conjunctie formula_stanga formula_dreapta) = uneste_ipoteze_fnc (extrage_clauze formula_stanga) (extrage_clauze formula_dreapta)
extrage_clauze (Disjunctie formula_stanga formula_dreapta) = disjunge_ipoteze_fnc (extrage_clauze formula_stanga) (extrage_clauze formula_dreapta)
extrage_clauze formula = adauga_clauza_fnc (Set.singleton formula) Set.empty

pregateste_clauze :: Formula -> Ipoteza
pregateste_clauze formula = extrage_clauze (skolemizeaza formula)

--Substitutia

substituie_pe_termen :: [(Termen, Termen)] -> Termen -> Termen
substituie_pe_termen [] termen = termen
substituie_pe_termen ((Variabila variabila_inlocuita, termen_inlocuitor) : restul_substitutiilor) (Variabila variabila)
  | Variabila variabila == Variabila variabila_inlocuita = 
    substituie_pe_termen ((Variabila variabila_inlocuita, termen_inlocuitor) : restul_substitutiilor) termen_inlocuitor
  | otherwise = substituie_pe_termen restul_substitutiilor (Variabila variabila)
substituie_pe_termen lista_substitutii (Functie numele_functiei termenii_functiei) =
  Functie numele_functiei (aplica_functie_pe_lista (substituie_pe_termen lista_substitutii) termenii_functiei)

substituie_pe_lista_de_termeni :: [(Termen, Termen)] -> [Termen] -> [Termen]
substituie_pe_lista_de_termeni _ [] = []
substituie_pe_lista_de_termeni lista_substitutii (termen:restul_termenilor) =
  substituie_pe_termen lista_substitutii termen : substituie_pe_lista_de_termeni lista_substitutii restul_termenilor

substituie_pe_formula :: [(Termen, Termen)] -> Formula -> Formula
substituie_pe_formula _ Contradictie = Contradictie
substituie_pe_formula _ Tautologie = Tautologie
substituie_pe_formula lista_substitutii (Predicat numele_predicatului termenii_predicatului) =
  Predicat numele_predicatului (substituie_pe_lista_de_termeni lista_substitutii termenii_predicatului)
substituie_pe_formula lista_substitutii (Negatie formula) = Negatie (substituie_pe_formula lista_substitutii formula)
substituie_pe_formula lista_substitutii (Conjunctie formula_stanga formula_dreapta) =
  Conjunctie (substituie_pe_formula lista_substitutii formula_stanga) (substituie_pe_formula lista_substitutii formula_dreapta)
substituie_pe_formula lista_substitutii (Disjunctie formula_stanga formula_dreapta) =
  Disjunctie (substituie_pe_formula lista_substitutii formula_stanga) (substituie_pe_formula lista_substitutii formula_dreapta)
substituie_pe_formula lista_substitutii (Implicatie formula_stanga formula_dreapta) =
  Implicatie (substituie_pe_formula lista_substitutii formula_stanga) (substituie_pe_formula lista_substitutii formula_dreapta)
substituie_pe_formula lista_substitutii (Echivalenta formula_stanga formula_dreapta) =
  Echivalenta (substituie_pe_formula lista_substitutii formula_stanga) (substituie_pe_formula lista_substitutii formula_dreapta)
substituie_pe_formula lista_substitutii (Universal variabila formula) = Universal variabila (substituie_pe_formula lista_substitutii formula)
substituie_pe_formula lista_substitutii (Existential variabila formula) = Existential variabila (substituie_pe_formula lista_substitutii formula)

substituie_pe_clauza :: [(Termen, Termen)] -> Clauza -> Clauza
substituie_pe_clauza lista_substitutii clauza = Set.map (substituie_pe_formula lista_substitutii) clauza

extrage_substitutii :: (Bool, [(Termen, Termen)]) -> [(Termen, Termen)]
extrage_substitutii (True, lista_substitutii) = lista_substitutii
extrage_substitutii (False, _) = []

--Unificarea

apare_in :: Termen -> Termen -> Bool
apare_in termen (Variabila variabila)
  | termen == Variabila variabila = True
  | otherwise = False
apare_in termen (Functie _ lista_termeni) = any (apare_in termen) lista_termeni

uneste_rezultate_unificare :: (Bool, [(Termen, Termen)]) -> (Bool, [(Termen, Termen)]) -> (Bool, [(Termen, Termen)])
uneste_rezultate_unificare (False, _) _ = (False, [])
uneste_rezultate_unificare _ (False, _) = (False, [])
uneste_rezultate_unificare (True, prima_substitutie) (True, a_doua_substitutie) = (True, reuniune prima_substitutie a_doua_substitutie)

unifica_termeni :: Termen -> Termen -> (Bool, [(Termen, Termen)])
unifica_termeni primul_termen al_doilea_termen
  | primul_termen == al_doilea_termen = (True, [])
unifica_termeni (Variabila variabila) termen
  | apare_in (Variabila variabila) termen = (False, [])
  | otherwise = (True, [(Variabila variabila, termen)])
unifica_termeni termen (Variabila variabila)
  | apare_in (Variabila variabila) termen = (False, [])
  | otherwise = (True, [(Variabila variabila, termen)])
unifica_termeni (Functie primul_nume primele_argumente) (Functie al_doilea_nume celelalte_argumente)
  | primul_nume == al_doilea_nume = unifica_liste_de_termeni primele_argumente celelalte_argumente
  | otherwise = (False, [])

unifica_liste_de_termeni :: [Termen] -> [Termen] -> (Bool, [(Termen, Termen)])
unifica_liste_de_termeni [] [] = (True, [])
unifica_liste_de_termeni (primul_termen:restul_primei_liste) (al_doilea_termen:restul_celei_de_a_doua_liste)
  | rezultat_unificare_curenta == (False, []) = (False, [])
  | substitutii_curente == [] = unifica_liste_de_termeni restul_primei_liste restul_celei_de_a_doua_liste
  | otherwise = uneste_rezultate_unificare rezultat_unificare_curenta rezultat_unificare_rest
  where
    rezultat_unificare_curenta = unifica_termeni primul_termen al_doilea_termen
    substitutii_curente = extrage_substitutii rezultat_unificare_curenta
    prima_lista_actualizata = substituie_pe_lista_de_termeni substitutii_curente restul_primei_liste
    a_doua_lista_actualizata = substituie_pe_lista_de_termeni substitutii_curente restul_celei_de_a_doua_liste
    rezultat_unificare_rest = unifica_liste_de_termeni prima_lista_actualizata a_doua_lista_actualizata
unifica_liste_de_termeni _ _ = (False, [])

unifica_literali :: Formula -> Formula -> (Bool, [(Termen, Termen)])
unifica_literali (Predicat primul_nume primele_argumente) (Negatie (Predicat al_doilea_nume celelalte_argumente))
  | primul_nume == al_doilea_nume = unifica_liste_de_termeni primele_argumente celelalte_argumente
  | otherwise = (False, [])
unifica_literali (Negatie (Predicat primul_nume primele_argumente)) (Predicat al_doilea_nume celelalte_argumente)
  | primul_nume == al_doilea_nume = unifica_liste_de_termeni primele_argumente celelalte_argumente
  | otherwise = (False, [])
unifica_literali _ _ = (False, [])

-- Rezolventele

nume_predicat_literal :: Formula -> String
nume_predicat_literal (Predicat nume_predicat _) = nume_predicat
nume_predicat_literal (Negatie (Predicat nume_predicat _)) = nume_predicat
nume_predicat_literal _ = ""

este_literal_pozitiv :: Formula -> Bool
este_literal_pozitiv (Predicat _ _) = True
este_literal_pozitiv _ = False

este_literal_negativ :: Formula -> Bool
este_literal_negativ (Negatie (Predicat _ _)) = True
este_literal_negativ _ = False

sunt_literali_candidati_pentru_rezolutie :: Formula -> Formula -> Bool
sunt_literali_candidati_pentru_rezolutie primul_literal al_doilea_literal
  | nume_predicat_literal primul_literal /= nume_predicat_literal al_doilea_literal = False
  | este_literal_pozitiv primul_literal && este_literal_negativ al_doilea_literal = True
  | este_literal_negativ primul_literal && este_literal_pozitiv al_doilea_literal = True
  | otherwise = False

sterge_literal_din_clauza :: Formula -> Clauza -> Clauza
sterge_literal_din_clauza literal clauza = Set.delete literal clauza

exista_literal_candidat_in_lista :: Formula -> [Formula] -> Bool
exista_literal_candidat_in_lista _ [] = False
exista_literal_candidat_in_lista literal (cap:coada)
  | sunt_literali_candidati_pentru_rezolutie literal cap = True
  | otherwise = exista_literal_candidat_in_lista literal coada

exista_pereche_candidata_intre_liste :: [Formula] -> [Formula] -> Bool
exista_pereche_candidata_intre_liste [] _ = False
exista_pereche_candidata_intre_liste (literal:restul_literalilor) lista_literalilor
  | exista_literal_candidat_in_lista literal lista_literalilor = True
  | otherwise = exista_pereche_candidata_intre_liste restul_literalilor lista_literalilor

clauzele_pot_rezolva :: Clauza -> Clauza -> Bool
clauzele_pot_rezolva prima_clauza a_doua_clauza =
  exista_pereche_candidata_intre_liste (Set.toList prima_clauza) (Set.toList a_doua_clauza)

standardizeaza_termen :: String -> Termen -> Termen
standardizeaza_termen sufix (Variabila variabila) = Variabila (variabila ++ sufix)
standardizeaza_termen sufix (Functie numele_functiei termenii_functiei) = Functie numele_functiei (aplica_functie_pe_lista (standardizeaza_termen sufix) termenii_functiei)

standardizeaza_formula :: String -> Formula -> Formula
standardizeaza_formula _ Contradictie = Contradictie
standardizeaza_formula _ Tautologie = Tautologie
standardizeaza_formula sufix (Predicat numele_predicatului termenii_predicatului) = Predicat numele_predicatului (aplica_functie_pe_lista (standardizeaza_termen sufix) termenii_predicatului)
standardizeaza_formula sufix (Negatie formula) = Negatie (standardizeaza_formula sufix formula)
standardizeaza_formula _ formula = formula

standardizeaza_clauza :: String -> Clauza -> Clauza
standardizeaza_clauza sufix clauza = Set.map (standardizeaza_formula sufix) clauza

genereaza_rezolventa :: Formula -> Formula -> Clauza -> Clauza -> (Bool, Clauza)
genereaza_rezolventa primul_literal al_doilea_literal prima_clauza a_doua_clauza
  | rezultat_unificare == (False, []) = (False, Set.empty)
  | otherwise = (True, substituie_pe_clauza (extrage_substitutii rezultat_unificare) 
  (Set.union (sterge_literal_din_clauza primul_literal prima_clauza) (sterge_literal_din_clauza al_doilea_literal a_doua_clauza)))
  where rezultat_unificare = unifica_literali primul_literal al_doilea_literal

adauga_rezolventa_daca_exista :: (Bool, Clauza) -> Ipoteza -> Ipoteza
adauga_rezolventa_daca_exista (False, _) ipoteza_rezolvente = ipoteza_rezolvente
adauga_rezolventa_daca_exista (True, clauza_rezolventa) ipoteza_rezolvente
  | este_clauza_tautologica clauza_rezolventa = ipoteza_rezolvente
  | otherwise = Set.insert clauza_rezolventa ipoteza_rezolvente

rezolva_literal_cu_clauza :: Formula -> [Formula] -> Clauza -> Clauza -> Ipoteza
rezolva_literal_cu_clauza _ [] _ _ = Set.empty
rezolva_literal_cu_clauza literal (cap:coada) prima_clauza a_doua_clauza
  | sunt_literali_candidati_pentru_rezolutie literal cap =
      adauga_rezolventa_daca_exista (genereaza_rezolventa literal cap prima_clauza a_doua_clauza) (rezolva_literal_cu_clauza literal coada prima_clauza a_doua_clauza)
  | otherwise = rezolva_literal_cu_clauza literal coada prima_clauza a_doua_clauza

rezolva_doua_clauze_standardizate :: [Formula] -> Clauza -> Clauza -> Ipoteza
rezolva_doua_clauze_standardizate [] _ _ = Set.empty
rezolva_doua_clauze_standardizate (literal:restul_literalilor) prima_clauza_completa a_doua_clauza =
  Set.union (rezolva_literal_cu_clauza literal (Set.toList a_doua_clauza) prima_clauza_completa a_doua_clauza)
            (rezolva_doua_clauze_standardizate restul_literalilor prima_clauza_completa a_doua_clauza)

rezolva_doua_clauze :: Clauza -> Clauza -> Ipoteza
rezolva_doua_clauze prima_clauza a_doua_clauza
  | Set.null prima_clauza = Set.empty
  | Set.null a_doua_clauza = Set.empty
  | not (clauzele_pot_rezolva prima_clauza a_doua_clauza) = Set.empty
  | otherwise = rezolva_doua_clauze_standardizate (Set.toList prima_clauza_standardizata) prima_clauza_standardizata a_doua_clauza_standardizata
  where prima_clauza_standardizata = standardizeaza_clauza "_1" prima_clauza
        a_doua_clauza_standardizata = standardizeaza_clauza "_2" a_doua_clauza

rezolva_o_clauza_cu_lista :: Clauza -> [Clauza] -> Ipoteza
rezolva_o_clauza_cu_lista _ [] = Set.empty
rezolva_o_clauza_cu_lista clauza (prima_clauza:restul_clauzelor) = Set.union (rezolva_doua_clauze clauza prima_clauza) (rezolva_o_clauza_cu_lista clauza restul_clauzelor)

rezolva_lista_de_clauze_cu_ipoteza :: [Clauza] -> Ipoteza -> Ipoteza
rezolva_lista_de_clauze_cu_ipoteza [] _ = Set.empty
rezolva_lista_de_clauze_cu_ipoteza (clauza:restul_clauzelor) ipoteza =
  Set.union (rezolva_o_clauza_cu_lista clauza (Set.toList ipoteza))
            (rezolva_lista_de_clauze_cu_ipoteza restul_clauzelor ipoteza)

rezolva_ipoteza_cu_ipoteza :: Ipoteza -> Ipoteza -> Ipoteza
rezolva_ipoteza_cu_ipoteza prima_ipoteza a_doua_ipoteza = rezolva_lista_de_clauze_cu_ipoteza (Set.toList prima_ipoteza) a_doua_ipoteza

--Factorizarea

sunt_literali_cu_aceeasi_polaritate :: Formula -> Formula -> Bool
sunt_literali_cu_aceeasi_polaritate primul_literal al_doilea_literal
  | este_literal_pozitiv primul_literal && este_literal_pozitiv al_doilea_literal = True
  | este_literal_negativ primul_literal && este_literal_negativ al_doilea_literal = True
  | otherwise = False

unifica_literali_cu_aceeasi_polaritate :: Formula -> Formula -> (Bool, [(Termen, Termen)])
unifica_literali_cu_aceeasi_polaritate (Predicat primul_nume primele_argumente) (Predicat al_doilea_nume celelalte_argumente)
  | primul_nume == al_doilea_nume = unifica_liste_de_termeni primele_argumente celelalte_argumente
  | otherwise = (False, [])
unifica_literali_cu_aceeasi_polaritate (Negatie (Predicat primul_nume primele_argumente)) (Negatie (Predicat al_doilea_nume celelalte_argumente))
  | primul_nume == al_doilea_nume = unifica_liste_de_termeni primele_argumente celelalte_argumente
  | otherwise = (False, [])
unifica_literali_cu_aceeasi_polaritate _ _ = (False, [])

factorizeaza_pereche_literali :: Formula -> Formula -> Clauza -> (Bool, Clauza)
factorizeaza_pereche_literali primul_literal al_doilea_literal clauza
  | primul_literal == al_doilea_literal = (False, Set.empty)
  | not (sunt_literali_cu_aceeasi_polaritate primul_literal al_doilea_literal) = (False, Set.empty)
  | rezultat_unificare == (False, []) = (False, Set.empty)
  | otherwise = (True, substituie_pe_clauza (extrage_substitutii rezultat_unificare) (Set.delete al_doilea_literal clauza))
  where
    rezultat_unificare = unifica_literali_cu_aceeasi_polaritate primul_literal al_doilea_literal

adauga_factor_daca_exista :: (Bool, Clauza) -> Ipoteza -> Ipoteza
adauga_factor_daca_exista (False, _) ipoteza_factori = ipoteza_factori
adauga_factor_daca_exista (True, clauza_factor) ipoteza_factori
  | este_clauza_tautologica clauza_factor = ipoteza_factori
  | otherwise = Set.insert clauza_factor ipoteza_factori

factorizeaza_literal_cu_lista :: Formula -> [Formula] -> Clauza -> Ipoteza
factorizeaza_literal_cu_lista _ [] _ = Set.empty
factorizeaza_literal_cu_lista literal (cap:coada) clauza =
  adauga_factor_daca_exista (factorizeaza_pereche_literali literal cap clauza) (factorizeaza_literal_cu_lista literal coada clauza)

factorizeaza_lista_literali :: [Formula] -> Clauza -> Ipoteza
factorizeaza_lista_literali [] _ = Set.empty
factorizeaza_lista_literali (literal:restul_literalilor) clauza =
  Set.union (factorizeaza_literal_cu_lista literal restul_literalilor clauza) (factorizeaza_lista_literali restul_literalilor clauza)

factorizeaza_clauza :: Clauza -> Ipoteza
factorizeaza_clauza clauza = factorizeaza_lista_literali (Set.toList clauza) clauza

factorizeaza_lista_clauze :: [Clauza] -> Ipoteza
factorizeaza_lista_clauze [] = Set.empty
factorizeaza_lista_clauze (clauza:restul_clauzelor) = Set.union (factorizeaza_clauza clauza) (factorizeaza_lista_clauze restul_clauzelor)

factorizeaza_ipoteza :: Ipoteza -> Ipoteza
factorizeaza_ipoteza ipoteza = factorizeaza_lista_clauze (Set.toList ipoteza)

inchide_ipoteza_la_factorizare :: Ipoteza -> Ipoteza
inchide_ipoteza_la_factorizare ipoteza
  | Set.member Set.empty ipoteza_curata = ipoteza_curata
  | Set.null factori_noi = ipoteza_curata
  | otherwise = inchide_ipoteza_la_factorizare (elimina_redundante (Set.union ipoteza_curata factori_noi))
  where
    ipoteza_curata = elimina_redundante ipoteza
    factori_noi = Set.difference (factorizeaza_ipoteza ipoteza_curata) ipoteza_curata

--Rezolutia Robinson

demonstreaza_incremental :: Int -> Ipoteza -> Ipoteza -> Bool
demonstreaza_incremental _ toate _
  | Set.member Set.empty toate = True
demonstreaza_incremental 0 _ _ = False
demonstreaza_incremental numar_pasi toate clauze_noi
  | Set.member Set.empty rezolvente_finale = True
  | Set.null rezolvente_finale = False
  | otherwise = demonstreaza_incremental (numar_pasi - 1) (elimina_redundante (Set.union toate rezolvente_finale)) rezolvente_finale
  where

    rezolvente_finale = Set.difference (inchide_ipoteza_la_factorizare (elimina_redundante (Set.difference (rezolva_ipoteza_cu_ipoteza clauze_noi toate) toate))) toate

demonstreaza_din_clauze :: Int -> Ipoteza -> Bool
demonstreaza_din_clauze numar_pasi ipoteza = demonstreaza_incremental numar_pasi ipoteza_extinsa ipoteza_extinsa
  where ipoteza_extinsa = inchide_ipoteza_la_factorizare ipoteza

demonstreaza_formula :: Int -> Formula -> Bool
demonstreaza_formula numar_pasi formula = demonstreaza_din_clauze numar_pasi (pregateste_clauze (Negatie formula))

--Inlocuirea variabilelor

variabile_din_termen :: Termen -> [Termen]
variabile_din_termen (Variabila variabila) = [Variabila variabila]
variabile_din_termen (Functie _ termeni) = variabile_din_lista_termeni termeni

variabile_din_lista_termeni :: [Termen] -> [Termen]
variabile_din_lista_termeni [] = []
variabile_din_lista_termeni (primul_termen:restul_termenilor) = reuniune (variabile_din_termen primul_termen) (variabile_din_lista_termeni restul_termenilor)

variabile_din_formula :: Formula -> [Termen]
variabile_din_formula Contradictie = []
variabile_din_formula Tautologie = []
variabile_din_formula (Predicat _ termeni) = variabile_din_lista_termeni termeni
variabile_din_formula (Negatie formula) = variabile_din_formula formula
variabile_din_formula (Conjunctie stanga dreapta) = reuniune (variabile_din_formula stanga) (variabile_din_formula dreapta)
variabile_din_formula (Disjunctie stanga dreapta) = reuniune (variabile_din_formula stanga) (variabile_din_formula dreapta)
variabile_din_formula (Implicatie stanga dreapta) = reuniune (variabile_din_formula stanga) (variabile_din_formula dreapta)
variabile_din_formula (Echivalenta stanga dreapta) = reuniune (variabile_din_formula stanga) (variabile_din_formula dreapta)
variabile_din_formula (Universal variabila formula) = reuniune (variabile_din_formula formula) [variabila]
variabile_din_formula (Existential variabila formula) = reuniune (variabile_din_formula formula) [variabila]

inlocuieste_toate_variabilele :: Termen -> [Termen] -> Formula -> Formula
inlocuieste_toate_variabilele _ [] formula = formula
inlocuieste_toate_variabilele variabila_aleasa (variabila:restul_variabilelor) formula =
  inlocuieste_toate_variabilele variabila_aleasa restul_variabilelor (inlocuieste_variabila_in_formula variabila variabila_aleasa formula)

uniformizeaza_variabilele :: Formula -> Formula
uniformizeaza_variabilele formula
  | variabile == [] = formula
  | otherwise = inlocuieste_toate_variabilele (primul_element variabile) variabile formula
  where variabile = variabile_din_formula formula

--Forma normala disjunctiva

curata_componenta_fnd :: Componenta -> Componenta
curata_componenta_fnd componenta = Set.delete Tautologie componenta

componenta_este_contradictorie :: Componenta -> Bool
componenta_este_contradictorie componenta = not (Set.null (Set.intersection componenta (Set.map complementar_literal componenta)))

este_componenta_inutila_fnd :: Componenta -> Bool
este_componenta_inutila_fnd componenta
  | Set.member Contradictie componenta = True
  | componenta_este_contradictorie (curata_componenta_fnd componenta) = True
  | otherwise = False

verifica_subset_componenta :: [Formula] -> Componenta -> Bool
verifica_subset_componenta [] _ = True
verifica_subset_componenta (primul_literal:restul_literalilor) componenta
  | Set.member primul_literal componenta = verifica_subset_componenta restul_literalilor componenta
  | otherwise = False

subsuma_componenta_fnd :: Componenta -> Componenta -> Bool
subsuma_componenta_fnd prima_componenta a_doua_componenta = verifica_subset_componenta (Set.toList prima_componenta) a_doua_componenta

verifica_subsumatoare_componenta :: Componenta -> [Componenta] -> Bool
verifica_subsumatoare_componenta _ [] = False
verifica_subsumatoare_componenta componenta (prima_componenta:restul_componentelor)
  | subsuma_componenta_fnd prima_componenta componenta = True
  | otherwise = verifica_subsumatoare_componenta componenta restul_componentelor

exista_subsumatoare_componenta :: Componenta -> Conjectura -> Bool
exista_subsumatoare_componenta componenta conjectura = verifica_subsumatoare_componenta componenta (Set.toList conjectura)

sterge_componente_subsumate_de_din_lista :: Componenta -> [Componenta] -> [Componenta]
sterge_componente_subsumate_de_din_lista _ [] = []
sterge_componente_subsumate_de_din_lista componenta (prima_componenta:restul_componentelor)
  | subsuma_componenta_fnd componenta prima_componenta = sterge_componente_subsumate_de_din_lista componenta restul_componentelor
  | otherwise = prima_componenta : sterge_componente_subsumate_de_din_lista componenta restul_componentelor

sterge_componente_subsumate_de :: Componenta -> Conjectura -> Conjectura
sterge_componente_subsumate_de componenta conjectura =
  Set.fromList (sterge_componente_subsumate_de_din_lista componenta (Set.toList conjectura))

adauga_componenta_fnd :: Componenta -> Conjectura -> Conjectura
adauga_componenta_fnd componenta conjectura
  | Set.member Set.empty conjectura = Set.singleton Set.empty
  | este_componenta_inutila_fnd componenta = conjectura
  | Set.null componenta_curata = Set.singleton Set.empty
  | exista_subsumatoare_componenta componenta_curata conjectura = conjectura
  | otherwise = Set.insert componenta_curata (sterge_componente_subsumate_de componenta_curata conjectura)
  where componenta_curata = curata_componenta_fnd componenta

adauga_lista_componente_fnd :: [Componenta] -> Conjectura -> Conjectura
adauga_lista_componente_fnd [] conjectura = conjectura
adauga_lista_componente_fnd (componenta:restul_componentelor) conjectura
  | Set.member Set.empty conjectura = Set.singleton Set.empty
  | otherwise = adauga_lista_componente_fnd restul_componentelor (adauga_componenta_fnd componenta conjectura)

uneste_conjecturi_fnd :: Conjectura -> Conjectura -> Conjectura
uneste_conjecturi_fnd prima_conjectura a_doua_conjectura
  | Set.member Set.empty prima_conjectura = Set.singleton Set.empty
  | Set.member Set.empty a_doua_conjectura = Set.singleton Set.empty
  | Set.null prima_conjectura = a_doua_conjectura
  | Set.null a_doua_conjectura = prima_conjectura
  | otherwise = adauga_lista_componente_fnd (Set.toList a_doua_conjectura) prima_conjectura

inmulteste_componenta_cu_lista :: Componenta -> [Componenta] -> Conjectura -> Conjectura
inmulteste_componenta_cu_lista _ [] rezultat = rezultat
inmulteste_componenta_cu_lista componenta (alta_componenta:restul_componentelor) rezultat
  | Set.member Set.empty rezultat = Set.singleton Set.empty
  | otherwise = inmulteste_componenta_cu_lista componenta restul_componentelor (adauga_componenta_fnd (Set.union componenta alta_componenta) rezultat)

inmulteste_lista_cu_conjectura :: [Componenta] -> Conjectura -> Conjectura -> Conjectura
inmulteste_lista_cu_conjectura [] _ rezultat = rezultat
inmulteste_lista_cu_conjectura (componenta:restul_componentelor) conjectura rezultat
  | Set.member Set.empty rezultat = Set.singleton Set.empty
  | otherwise = inmulteste_lista_cu_conjectura restul_componentelor conjectura (inmulteste_componenta_cu_lista componenta (Set.toList conjectura) rezultat)

inmulteste_conjecturi_fnd :: Conjectura -> Conjectura -> Conjectura
inmulteste_conjecturi_fnd prima_conjectura a_doua_conjectura
  | Set.null prima_conjectura = Set.empty
  | Set.null a_doua_conjectura = Set.empty
  | Set.member Set.empty prima_conjectura = a_doua_conjectura
  | Set.member Set.empty a_doua_conjectura = prima_conjectura
  | otherwise = inmulteste_lista_cu_conjectura (Set.toList prima_conjectura) a_doua_conjectura Set.empty

extrage_componente :: Formula -> Conjectura
extrage_componente Contradictie = Set.empty
extrage_componente Tautologie = Set.singleton Set.empty
extrage_componente (Disjunctie formula_stanga formula_dreapta) = uneste_conjecturi_fnd (extrage_componente formula_stanga) (extrage_componente formula_dreapta)
extrage_componente (Conjunctie formula_stanga formula_dreapta) = inmulteste_conjecturi_fnd (extrage_componente formula_stanga) (extrage_componente formula_dreapta)
extrage_componente formula = adauga_componenta_fnd (Set.singleton formula) Set.empty

--Rezolutie proprietara

detecteaza_contradictie :: Componenta -> Bool
detecteaza_contradictie componenta = not(Set.null (Set.intersection componenta (Set.map complementar_literal componenta)))

elimina_contradictii :: Conjectura -> Conjectura
elimina_contradictii conjectura = Set.filter (not. detecteaza_contradictie) conjectura

este_contradictie :: Conjectura -> Bool
este_contradictie conjectura = Set.null (elimina_contradictii conjectura)

pregateste_rationamentul :: Formula -> Conjectura
pregateste_rationamentul formula = extrage_componente (uniformizeaza_variabilele (skolemizeaza formula))

testeaza_limitat_dependenta :: Formula -> Formula -> String
testeaza_limitat_dependenta teorie conjectura
  | este_contradictie (pregateste_rationamentul (Conjunctie teorie conjectura))
  = "Conjectura este in contradictie cu teoria."
  | este_contradictie (pregateste_rationamentul (Conjunctie teorie (Negatie conjectura)))
  = "Conjectura este o consecinta a teoriei."
  | este_contradictie (pregateste_rationamentul (Implicatie teorie conjectura))
  && este_contradictie (pregateste_rationamentul (Implicatie teorie (Negatie conjectura)))
  = "Conjectura este independenta de teorie."
  | este_contradictie (pregateste_rationamentul (Implicatie teorie conjectura))
  = "Conjectura nu poate fi demonstrata adevarata din teorie."
  | este_contradictie (pregateste_rationamentul (Implicatie teorie (Negatie conjectura)))
  = "Conjectura nu poate fi demonstrata falsa din teorie."
  | otherwise = "Nu se poate determina relatia dintre teorie si conjectura."

--Rezolutie hibrida

demonstreaza_formula_uniformizata :: Int -> Formula -> Bool
demonstreaza_formula_uniformizata numar_pasi formula = demonstreaza_din_clauze numar_pasi (extrage_clauze (uniformizeaza_variabilele (skolemizeaza (Negatie formula))))


