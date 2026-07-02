{-# OPTIONS_GHC -Wno-unrecognised-pragmas #-}
{-# HLINT ignore "Use camelCase" #-}
{-# HLINT ignore "Use foldr" #-}

import Algoritm
import NBG
import qualified Data.Set as Set
import Data.Time.Clock
import Text.Printf
import System.IO
import System.Timeout
import System.Environment (getArgs, getExecutablePath)
import Control.Exception (SomeException, try, displayException)
import Data.Time.LocalTime (getZonedTime)
import Data.Time.Format (defaultTimeLocale, formatTime)
import Data.List (isInfixOf)
import Data.Char (toLower)
import System.Directory (createDirectoryIfMissing)
import System.FilePath ((</>), takeDirectory)
import GHC.IO.Handle (hDuplicateTo)

-- ============================================================
-- SETARI DE RULARE
-- ============================================================

data ConfigRulare = ConfigRulare
  { limita_pasi_config :: Int
  , timeout_secunde_config :: Int
  } deriving Show

-- Raportul complet se scrie in fisier, nu in fereastra grafica.

-- ============================================================
-- EXEMPLELE APLICATIEI
-- ============================================================

data TipRobinson
  = RobinsonPeFormulaDirecta
  | RobinsonPeImplicatie
  deriving (Eq, Show)

data Exemplu = Exemplu
  { id_exemplu :: String
  , titlu_exemplu :: String
  , descriere_exemplu :: String
  , teorie_exemplu :: Formula
  , conjectura_exemplu :: Formula
  , tip_robinson_exemplu :: TipRobinson
  }

formula_1 :: Formula
formula_1 =
  Universal (Variabila "x")
    (Universal (Variabila "y")
      (Conjunctie
        (Predicat "P" [Variabila "x"])
        (Negatie (Predicat "P" [Variabila "y"]))))

formula_2 :: Formula
formula_2 =
  Universal (Variabila "x")
    (Existential (Variabila "y")
      (Universal (Variabila "z")
        (Echivalenta
          (Predicat "apartine" [Variabila "x", Variabila "z"])
          (Negatie (Predicat "apartine" [Variabila "y", Variabila "z"])))))

formula_3 :: Formula
formula_3 =
  Existential (Variabila "e0")
    (Universal (Variabila "x0")
      (Negatie
        (Predicat "apartine" [Variabila "x0", Variabila "e0"])))

formula_4 :: Formula
formula_4 =
  Universal (Variabila "x")
    (Existential (Variabila "y")
      (Universal (Variabila "z")
        (Echivalenta
          (Predicat "apartine" [Variabila "x", Variabila "z"])
          (Negatie (Predicat "apartine" [Variabila "z", Variabila "y"])))))

formula_5 :: Formula
formula_5 =
  Existential (Variabila "R")
    (Universal (Variabila "X")
      (Echivalenta
        (Predicat "apartine" [Variabila "X", Variabila "R"])
        (Negatie (Predicat "apartine" [Variabila "X", Variabila "X"]))))

teorie_3 :: Formula
teorie_3 = Conjunctie axioma_intersectiei axioma_complementului

exemplul_1 :: Exemplu
exemplul_1 = Exemplu
  { id_exemplu = "1"
  , titlu_exemplu = "Formula 1 - contradictie simpla cu P"
  , descriere_exemplu = "Formula autonoma: forall x forall y (P(x) & not P(y))."
  , teorie_exemplu = Tautologie
  , conjectura_exemplu = formula_1
  , tip_robinson_exemplu = RobinsonPeFormulaDirecta
  }

exemplul_2 :: Exemplu
exemplul_2 = Exemplu
  { id_exemplu = "2"
  , titlu_exemplu = "Formula 2 - apartenenta/complementare pe dreapta"
  , descriere_exemplu = "Formula autonoma: forall x exists y forall z (x in z <-> not (y in z))."
  , teorie_exemplu = Tautologie
  , conjectura_exemplu = formula_2
  , tip_robinson_exemplu = RobinsonPeFormulaDirecta
  }

exemplul_3 :: Exemplu
exemplul_3 = Exemplu
  { id_exemplu = "3"
  , titlu_exemplu = "Formula 3 - existenta clasei vide din doua axiome"
  , descriere_exemplu = "Teorie: axioma intersectiei & axioma complementului. Conjectura: exists e forall x not (x in e)."
  , teorie_exemplu = teorie_3
  , conjectura_exemplu = formula_3
  , tip_robinson_exemplu = RobinsonPeImplicatie
  }

exemplul_4 :: Exemplu
exemplul_4 = Exemplu
  { id_exemplu = "4"
  , titlu_exemplu = "Formula 4 - apartenenta/complementare pe stanga"
  , descriere_exemplu = "Formula autonoma: forall x exists y forall z (x in z <-> not (z in y))."
  , teorie_exemplu = Tautologie
  , conjectura_exemplu = formula_4
  , tip_robinson_exemplu = RobinsonPeFormulaDirecta
  }

exemplul_5 :: Exemplu
exemplul_5 = Exemplu
  { id_exemplu = "5"
  , titlu_exemplu = "Formula 5 - paradoxul lui Russell"
  , descriere_exemplu = "Formula autonoma: exists R forall X (X in R <-> not (X in X))."
  , teorie_exemplu = Tautologie
  , conjectura_exemplu = formula_5
  , tip_robinson_exemplu = RobinsonPeFormulaDirecta
  }

selecteaza_exemplu :: String -> Exemplu
selecteaza_exemplu "1" = exemplul_1
selecteaza_exemplu "2" = exemplul_2
selecteaza_exemplu "3" = exemplul_3
selecteaza_exemplu "4" = exemplul_4
selecteaza_exemplu "5" = exemplul_5
selecteaza_exemplu _ = exemplul_3

aplica_negarea_ceruta :: Bool -> Exemplu -> Exemplu
aplica_negarea_ceruta False exemplu = exemplu
aplica_negarea_ceruta True exemplu = exemplu
  { titlu_exemplu = titlu_exemplu exemplu ++ " - formula negata"
  , descriere_exemplu = descriere_exemplu exemplu ++ " Formula/conjectura a fost negata inainte de test."
  , conjectura_exemplu = Negatie (conjectura_exemplu exemplu)
  }

-- ============================================================
-- AFISARE LIZIBILA
-- ============================================================

afiseaza_termen :: Termen -> String
afiseaza_termen (Variabila nume) = nume
afiseaza_termen (Functie nume []) = nume ++ "()"
afiseaza_termen (Functie nume argumente) = nume ++ "(" ++ separa_cu ", " (map afiseaza_termen argumente) ++ ")"

afiseaza_formula :: Formula -> String
afiseaza_formula Contradictie = "CONT"
afiseaza_formula Tautologie = "TAUT"
afiseaza_formula (Predicat "apartine" [stanga, dreapta]) = afiseaza_termen stanga ++ " in " ++ afiseaza_termen dreapta
afiseaza_formula (Predicat nume termeni) = nume ++ "(" ++ separa_cu ", " (map afiseaza_termen termeni) ++ ")"
afiseaza_formula (Negatie formula) = "not (" ++ afiseaza_formula formula ++ ")"
afiseaza_formula (Conjunctie stanga dreapta) = "(" ++ afiseaza_formula stanga ++ " & " ++ afiseaza_formula dreapta ++ ")"
afiseaza_formula (Disjunctie stanga dreapta) = "(" ++ afiseaza_formula stanga ++ " V " ++ afiseaza_formula dreapta ++ ")"
afiseaza_formula (Implicatie stanga dreapta) = "(" ++ afiseaza_formula stanga ++ " -> " ++ afiseaza_formula dreapta ++ ")"
afiseaza_formula (Echivalenta stanga dreapta) = "(" ++ afiseaza_formula stanga ++ " <-> " ++ afiseaza_formula dreapta ++ ")"
afiseaza_formula (Universal variabila formula) = "forall " ++ afiseaza_termen variabila ++ " (" ++ afiseaza_formula formula ++ ")"
afiseaza_formula (Existential variabila formula) = "exists " ++ afiseaza_termen variabila ++ " (" ++ afiseaza_formula formula ++ ")"

separa_cu :: String -> [String] -> String
separa_cu _ [] = ""
separa_cu _ [element] = element
separa_cu separator (element:restul) = element ++ separator ++ separa_cu separator restul

afiseaza_clauza :: Clauza -> String
afiseaza_clauza clauza
  | Set.null clauza = "{}"
  | otherwise = "{ " ++ separa_cu ", " (map afiseaza_formula (Set.toList clauza)) ++ " }"

afiseaza_ipoteza :: Ipoteza -> String
afiseaza_ipoteza ipoteza
  | Set.null ipoteza = "(nicio clauza)\n"
  | otherwise = afiseaza_clauze_numerotate 1 (Set.toList ipoteza)

afiseaza_clauze_numerotate :: Int -> [Clauza] -> String
afiseaza_clauze_numerotate _ [] = ""
afiseaza_clauze_numerotate numar (clauza:restul) =
  "C" ++ show numar ++ " = " ++ afiseaza_clauza clauza ++ "\n" ++
  afiseaza_clauze_numerotate (numar + 1) restul

afiseaza_ipoteza_limitat :: Int -> Ipoteza -> String
afiseaza_ipoteza_limitat limita ipoteza
  | Set.null ipoteza = "(nicio clauza)\n"
  | otherwise =
      afiseaza_clauze_numerotate 1 (take limita lista_clauze) ++
      mesaj_rest
  where
    lista_clauze = Set.toList ipoteza
    total = Set.size ipoteza
    rest = total - limita
    mesaj_rest = if rest > 0
      then "... inca " ++ show rest ++ " clauze nu au fost afisate, ca sa nu se blocheze interfata.\n"
      else ""

afiseaza_componenta :: Componenta -> String
afiseaza_componenta componenta
  | Set.null componenta = "{}"
  | otherwise = "{ " ++ separa_cu ", " (map afiseaza_formula (Set.toList componenta)) ++ " }"

afiseaza_conjectura :: Conjectura -> String
afiseaza_conjectura conjectura
  | Set.null conjectura = "(nicio componenta necontradictorie)\n"
  | otherwise = afiseaza_componente_numerotate 1 (Set.toList conjectura)

afiseaza_componente_numerotate :: Int -> [Componenta] -> String
afiseaza_componente_numerotate _ [] = ""
afiseaza_componente_numerotate numar (componenta:restul) =
  "D" ++ show numar ++ " = " ++ afiseaza_componenta componenta ++ "\n" ++
  afiseaza_componente_numerotate (numar + 1) restul

afiseaza_substitutie :: [(Termen, Termen)] -> String
afiseaza_substitutie [] = "{}"
afiseaza_substitutie substitutii =
  "{ " ++ separa_cu ", " (map afiseaza_pereche_substitutie substitutii) ++ " }"

afiseaza_pereche_substitutie :: (Termen, Termen) -> String
afiseaza_pereche_substitutie (stanga, dreapta) = afiseaza_termen stanga ++ " |-> " ++ afiseaza_termen dreapta

sectiune :: String -> IO ()
sectiune titlu = do
  putStrLn ""
  putStrLn "============================================================"
  putStrLn titlu
  putStrLn "============================================================"

subsectiune :: String -> IO ()
subsectiune titlu = do
  putStrLn ""
  putStrLn ("--- " ++ titlu ++ " ---")

formateaza_timp :: NominalDiffTime -> String
formateaza_timp timp = printf "%.6f secunde" (realToFrac timp :: Double)

ora_locala_curenta :: IO String
ora_locala_curenta = do
  timp <- getZonedTime
  return (formatTime defaultTimeLocale "%d.%m.%Y %H:%M:%S %Z" timp)

curata_mesaj_eveniment :: String -> String
curata_mesaj_eveniment [] = []
curata_mesaj_eveniment (caracter:restul)
  | caracter == '\n' = ' ' : curata_mesaj_eveniment restul
  | caracter == '\r' = ' ' : curata_mesaj_eveniment restul
  | otherwise = caracter : curata_mesaj_eveniment restul

scrie_eveniment :: String -> String -> String -> IO ()
scrie_eveniment tip metoda mesaj = do
  hPutStrLn stderr ("EVENIMENT|" ++ tip ++ "|" ++ metoda ++ "|" ++ curata_mesaj_eveniment mesaj)
  hFlush stderr

este_stack_overflow :: SomeException -> Bool
este_stack_overflow exceptie = "stack overflow" `isInfixOf` map toLower (displayException exceptie)

-- ============================================================
-- REZOLUTIE ROBINSON TRASABILA
-- ============================================================

data RezultatRobinson
  = ClauzaVida Int
  | SaturareFaraClauzaVida Int
  | LimitaDePasi Int
  deriving Show

data Derivare = Derivare
  { derivare_clauza_stanga :: Clauza
  , derivare_clauza_dreapta :: Clauza
  , derivare_literal_stang :: Formula
  , derivare_literal_drept :: Formula
  , derivare_substitutie :: [(Termen, Termen)]
  , derivare_rezolventa :: Clauza
  } deriving (Eq, Ord, Show)

formula_refutata_robinson :: Exemplu -> Formula
formula_refutata_robinson exemplu
  | tip_robinson_exemplu exemplu == RobinsonPeFormulaDirecta = Negatie (conjectura_exemplu exemplu)
  | otherwise = Negatie (Implicatie (teorie_exemplu exemplu) (conjectura_exemplu exemplu))

text_test_robinson :: Exemplu -> String
text_test_robinson exemplu
  | tip_robinson_exemplu exemplu == RobinsonPeFormulaDirecta =
      "Se testeaza validitatea formulei autonome F prin refutarea formulei not F."
  | otherwise =
      "Se testeaza implicatia T -> G prin refutarea formulei not (T -> G)."

text_rezultat_robinson :: Exemplu -> RezultatRobinson -> String
text_rezultat_robinson exemplu (ClauzaVida pas)
  | tip_robinson_exemplu exemplu == RobinsonPeFormulaDirecta =
      "A fost derivata clauza vida la pasul " ++ show pas ++ ".\n" ++
      "Concluzie: negatia formulei testate este nesatisfiabila; formula testata este valida logic.\n"
  | otherwise =
      "A fost derivata clauza vida la pasul " ++ show pas ++ ".\n" ++
      "Concluzie: teoria implica formula/conjectura selectata.\n"
text_rezultat_robinson exemplu (SaturareFaraClauzaVida pas)
  | tip_robinson_exemplu exemplu == RobinsonPeFormulaDirecta =
      "Nu mai apar clauze noi dupa pasul " ++ show pas ++ ".\n" ++
      "Setul de clauze pentru not F s-a saturat fara clauza vida.\n" ++
      "Concluzie: formula testata nu a fost demonstrata valida prin aceasta refutare.\n"
  | otherwise =
      "Nu mai apar clauze noi dupa pasul " ++ show pas ++ ".\n" ++
      "Setul s-a saturat fara clauza vida.\n"
text_rezultat_robinson exemplu (LimitaDePasi pas)
  | tip_robinson_exemplu exemplu == RobinsonPeFormulaDirecta =
      "S-a atins limita de " ++ show pas ++ " pasi.\n" ++
      "Nu se poate decide validitatea formulei din aceasta rulare limitata.\n"
  | otherwise =
      "S-a atins limita de " ++ show pas ++ " pasi.\n" ++
      "Nu se poate trage o concluzie din aceasta rulare limitata.\n"

derivari_doua_clauze :: Clauza -> Clauza -> [Derivare]
derivari_doua_clauze prima_clauza a_doua_clauza
  | Set.null prima_clauza = []
  | Set.null a_doua_clauza = []
  | otherwise = derivari_din_literali (Set.toList prima_standardizata) (Set.toList a_doua_standardizata) prima_standardizata a_doua_standardizata
  where
    prima_standardizata = standardizeaza_clauza "_1" prima_clauza
    a_doua_standardizata = standardizeaza_clauza "_2" a_doua_clauza

derivari_din_literali :: [Formula] -> [Formula] -> Clauza -> Clauza -> [Derivare]
derivari_din_literali [] _ _ _ = []
derivari_din_literali (literal:restul) literali_dreapta prima_clauza a_doua_clauza =
  derivari_pentru_literal literal literali_dreapta prima_clauza a_doua_clauza ++
  derivari_din_literali restul literali_dreapta prima_clauza a_doua_clauza

derivari_pentru_literal :: Formula -> [Formula] -> Clauza -> Clauza -> [Derivare]
derivari_pentru_literal _ [] _ _ = []
derivari_pentru_literal literal_stang (literal_drept:restul) prima_clauza a_doua_clauza
  | not (sunt_literali_candidati_pentru_rezolutie literal_stang literal_drept) =
      derivari_pentru_literal literal_stang restul prima_clauza a_doua_clauza
  | rezultat_unificare == (False, []) =
      derivari_pentru_literal literal_stang restul prima_clauza a_doua_clauza
  | este_clauza_tautologica rezolventa =
      derivari_pentru_literal literal_stang restul prima_clauza a_doua_clauza
  | otherwise =
      Derivare prima_clauza a_doua_clauza literal_stang literal_drept substitutii rezolventa :
      derivari_pentru_literal literal_stang restul prima_clauza a_doua_clauza
  where
    rezultat_unificare = unifica_literali literal_stang literal_drept
    substitutii = extrage_substitutii rezultat_unificare
    rest_clauze = Set.union
      (sterge_literal_din_clauza literal_stang prima_clauza)
      (sterge_literal_din_clauza literal_drept a_doua_clauza)
    rezolventa = substituie_pe_clauza substitutii rest_clauze

derivari_o_clauza_cu_lista :: Clauza -> [Clauza] -> [Derivare]
derivari_o_clauza_cu_lista _ [] = []
derivari_o_clauza_cu_lista clauza (prima:restul) =
  derivari_doua_clauze clauza prima ++ derivari_o_clauza_cu_lista clauza restul

derivari_lista_cu_ipoteza :: [Clauza] -> Ipoteza -> [Derivare]
derivari_lista_cu_ipoteza [] _ = []
derivari_lista_cu_ipoteza (clauza:restul) ipoteza =
  derivari_o_clauza_cu_lista clauza (Set.toList ipoteza) ++ derivari_lista_cu_ipoteza restul ipoteza

derivari_ipoteze :: Ipoteza -> Ipoteza -> [Derivare]
derivari_ipoteze prima_ipoteza a_doua_ipoteza = derivari_lista_cu_ipoteza (Set.toList prima_ipoteza) a_doua_ipoteza

afiseaza_derivare :: Int -> Derivare -> String
afiseaza_derivare numar derivare =
  "Derivarea " ++ show numar ++ "\n" ++
  "  Clauza veche/noua 1: " ++ afiseaza_clauza (derivare_clauza_stanga derivare) ++ "\n" ++
  "  Clauza veche/noua 2: " ++ afiseaza_clauza (derivare_clauza_dreapta derivare) ++ "\n" ++
  "  Literali rezolvati: " ++ afiseaza_formula (derivare_literal_stang derivare) ++
  "  si  " ++ afiseaza_formula (derivare_literal_drept derivare) ++ "\n" ++
  "  Substitutia: " ++ afiseaza_substitutie (derivare_substitutie derivare) ++ "\n" ++
  "  Rezolventa: " ++ afiseaza_clauza (derivare_rezolventa derivare) ++ "\n"

afiseaza_derivari :: [Derivare] -> String
afiseaza_derivari [] = "(nicio derivare noua gasita)\n"
afiseaza_derivari derivari = afiseaza_derivari_de_la 1 derivari

afiseaza_derivari_de_la :: Int -> [Derivare] -> String
afiseaza_derivari_de_la _ [] = ""
afiseaza_derivari_de_la numar (derivare:restul) =
  afiseaza_derivare numar derivare ++ "\n" ++ afiseaza_derivari_de_la (numar + 1) restul

ruleaza_pasi_robinson :: ConfigRulare -> Exemplu -> Int -> Int -> Ipoteza -> Ipoteza -> IO RezultatRobinson
ruleaza_pasi_robinson config exemplu pas pasi_ramasi toate clauze_noi
  | Set.member Set.empty toate = return (ClauzaVida pas)
  | pasi_ramasi == 0 = return (LimitaDePasi pas)
  | otherwise = do
      scrie_eveniment "PAS" "ROBINSON" ("Pasul " ++ show pas ++ " din " ++ show (limita_pasi_config config))
      let rezolvente_brute = rezolva_ipoteza_cu_ipoteza clauze_noi toate
          rezolvente_neexistente = Set.difference rezolvente_brute toate
          rezolvente_curatate = elimina_redundante rezolvente_neexistente
          dupa_factorizare = inchide_ipoteza_la_factorizare rezolvente_curatate
          rezolvente_finale = Set.difference dupa_factorizare toate
          toate_noi = elimina_redundante (Set.union toate rezolvente_finale)
          derivari_care_dau_clauze_noi =
            filter (\d -> Set.member (derivare_rezolventa d) rezolvente_neexistente)
              (derivari_ipoteze clauze_noi toate)

      sectiune ("PASUL " ++ show pas)
      putStrLn ("Clauze totale inaintea pasului: " ++ show (Set.size toate))
      putStrLn ("Clauze noi folosite ca frontiera: " ++ show (Set.size clauze_noi))

      subsectiune "Frontiera pasului: clauzele noi"
      putStr (afiseaza_ipoteza clauze_noi)

      subsectiune "Ipoteza curenta: toate clauzele cunoscute"
      putStr (afiseaza_ipoteza toate)

      subsectiune "Derivari care produc rezolvente care nu existau deja"
      putStr (afiseaza_derivari derivari_care_dau_clauze_noi)

      subsectiune "Rezolvente brute"
      putStr (afiseaza_ipoteza rezolvente_brute)

      subsectiune "Rezolvente care nu existau deja"
      putStr (afiseaza_ipoteza rezolvente_neexistente)

      subsectiune "Dupa eliminarea redundantelor"
      putStr (afiseaza_ipoteza rezolvente_curatate)

      subsectiune "Dupa inchiderea la factorizare"
      putStr (afiseaza_ipoteza dupa_factorizare)

      subsectiune "Rezolvente finale ale pasului"
      putStr (afiseaza_ipoteza rezolvente_finale)

      subsectiune "Toate clauzele dupa pas"
      putStr (afiseaza_ipoteza toate_noi)
      hFlush stdout

      if Set.member Set.empty rezolvente_finale
        then return (ClauzaVida pas)
        else if Set.null rezolvente_finale
          then return (SaturareFaraClauzaVida pas)
          else ruleaza_pasi_robinson config exemplu (pas + 1) (pasi_ramasi - 1) toate_noi rezolvente_finale

executa_robinson :: ConfigRulare -> Exemplu -> IO RezultatRobinson
executa_robinson config exemplu = do
  let formula_refutata = formula_refutata_robinson exemplu
      fnn = forma_normala_negatii formula_refutata
      prenex = forma_prenex formula_refutata
      skolem = skolemizeaza formula_refutata
      clauze_initiale = extrage_clauze skolem
      clauze_initiale_extinse = inchide_ipoteza_la_factorizare clauze_initiale

  sectiune "TEST ROBINSON"
  putStrLn (titlu_exemplu exemplu)
  putStrLn (descriere_exemplu exemplu)
  putStrLn (text_test_robinson exemplu)

  subsectiune "Teorie folosita"
  putStrLn (afiseaza_formula (teorie_exemplu exemplu))

  subsectiune "Formula / conjectura"
  putStrLn (afiseaza_formula (conjectura_exemplu exemplu))

  subsectiune "Formula refutata de Robinson"
  putStrLn (afiseaza_formula formula_refutata)

  subsectiune "FNN"
  putStrLn (afiseaza_formula fnn)

  subsectiune "Forma prenex"
  putStrLn (afiseaza_formula prenex)

  subsectiune "Forma Skolem"
  putStrLn (afiseaza_formula skolem)

  subsectiune "Clauze initiale"
  putStr (afiseaza_ipoteza clauze_initiale)

  subsectiune "Clauze dupa factorizarea initiala"
  putStr (afiseaza_ipoteza clauze_initiale_extinse)

  if Set.member Set.empty clauze_initiale_extinse
    then return (ClauzaVida 0)
    else ruleaza_pasi_robinson config exemplu 1 (limita_pasi_config config) clauze_initiale_extinse clauze_initiale_extinse

ruleaza_robinson :: ConfigRulare -> Exemplu -> IO ()
ruleaza_robinson config exemplu = do
  ora_start <- ora_locala_curenta
  inceput <- getCurrentTime
  scrie_eveniment "START" "ROBINSON" (titlu_exemplu exemplu ++ " | " ++ ora_start)
  rezultat_incercare <- try (timeout (timeout_secunde_config config * 1000000) (executa_robinson config exemplu)) :: IO (Either SomeException (Maybe RezultatRobinson))
  sfarsit <- getCurrentTime
  ora_sfarsit <- ora_locala_curenta
  let durata = diffUTCTime sfarsit inceput
  case rezultat_incercare of
    Left exceptie -> do
      let stare = if este_stack_overflow exceptie then "STACK_OVERFLOW" else "EROARE"
          mesaj = if este_stack_overflow exceptie
            then "Rezolutia Robinson s-a oprit din cauza depasirii stivei."
            else "Rezolutia Robinson s-a oprit cu eroarea: " ++ displayException exceptie
      putStrLn mesaj
      scrie_eveniment "FINAL" "ROBINSON" (stare ++ "; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=" ++ mesaj)
    Right Nothing -> do
      let mesaj = "TIMEOUT dupa " ++ show (timeout_secunde_config config) ++ " secunde."
      putStrLn mesaj
      scrie_eveniment "FINAL" "ROBINSON" ("TIMEOUT; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=Timeout dupa " ++ show (timeout_secunde_config config) ++ " secunde")
    Right (Just rezultat) -> do
      let stare = case rezultat of
            LimitaDePasi _ -> "LIMITA_PASI"
            _ -> "REZULTAT"
          mesaj = text_rezultat_robinson exemplu rezultat
      sectiune "REZULTAT FINAL ROBINSON"
      putStr mesaj
      putStrLn ("Durata: " ++ formateaza_timp durata)
      scrie_eveniment "FINAL" "ROBINSON" (stare ++ "; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=" ++ mesaj)

-- ============================================================
-- REZOLUTIA PROPRIETARA
-- ============================================================

data RezultatProprietar = RezultatProprietar
  { titlu_rezultat_proprietar :: String
  , contradictorie_proprietar :: Bool
  , durata_proprietar :: NominalDiffTime
  , stare_proprietar :: String
  , mesaj_proprietar :: String
  }

data CazProprietar = CazProprietar String Formula

cazuri_proprietare_pentru :: Exemplu -> [CazProprietar]
cazuri_proprietare_pentru exemplu =
  [ CazProprietar "1. Teoria implica formula/conjectura: T -> G" (Implicatie t g)
  , CazProprietar "2. Teoria implica negatia formulei/conjecturii: T -> not G" (Implicatie t (Negatie g))
  , CazProprietar "3. Teoria conjuncta cu formula/conjectura: T & G" (Conjunctie t g)
  , CazProprietar "4. Teoria conjuncta cu negatia formulei/conjecturii: T & not G" (Conjunctie t (Negatie g))
  ]
  where
    t = teorie_exemplu exemplu
    g = conjectura_exemplu exemplu

executa_caz_proprietar :: CazProprietar -> IO RezultatProprietar
executa_caz_proprietar (CazProprietar titlu formula_initiala) = do
  inceput <- getCurrentTime
  let fnn = forma_normala_negatii formula_initiala
      prenex = forma_prenex formula_initiala
      skolem = skolemizeaza formula_initiala
      uniformizata = uniformizeaza_variabilele skolem
      componente = extrage_componente uniformizata
      este_nesatisfiabila = este_contradictie componente
  este_nesatisfiabila `seq` return ()
  sfarsit <- getCurrentTime
  let durata = diffUTCTime sfarsit inceput
      rezultat_text = if este_nesatisfiabila
        then "Toate componentele FND sunt contradictorii. Formula uniformizata este nesatisfiabila."
        else "Exista cel putin o componenta FND necontradictorie. Formula uniformizata este satisfiabila."

  sectiune titlu
  subsectiune "Formula initiala"
  putStrLn (afiseaza_formula formula_initiala)
  subsectiune "FNN"
  putStrLn (afiseaza_formula fnn)
  subsectiune "Forma prenex"
  putStrLn (afiseaza_formula prenex)
  subsectiune "Forma Skolem"
  putStrLn (afiseaza_formula skolem)
  subsectiune "Forma uniformizata"
  putStrLn (afiseaza_formula uniformizata)
  subsectiune "Componente FND"
  putStr (afiseaza_conjectura componente)
  subsectiune "Rezultat"
  putStrLn rezultat_text
  putStrLn ("Timp de executie: " ++ formateaza_timp durata)
  hFlush stdout

  return (RezultatProprietar titlu este_nesatisfiabila durata "REZULTAT" rezultat_text)

executa_caz_proprietar_protejat :: ConfigRulare -> CazProprietar -> IO RezultatProprietar
executa_caz_proprietar_protejat config caz@(CazProprietar titlu _) = do
  ora_start <- ora_locala_curenta
  scrie_eveniment "START" "PROPRIETARA" (titlu ++ " | " ++ ora_start)
  inceput <- getCurrentTime
  rezultat_incercare <- try (timeout (timeout_secunde_config config * 1000000) (executa_caz_proprietar caz)) :: IO (Either SomeException (Maybe RezultatProprietar))
  sfarsit <- getCurrentTime
  ora_sfarsit <- ora_locala_curenta
  let durata = diffUTCTime sfarsit inceput
  case rezultat_incercare of
    Left exceptie -> do
      let stare = if este_stack_overflow exceptie then "STACK_OVERFLOW" else "EROARE"
          mesaj = if este_stack_overflow exceptie
            then "Executia proprietara s-a oprit din cauza depasirii stivei."
            else "Executia proprietara s-a oprit cu eroarea: " ++ displayException exceptie
      putStrLn mesaj
      scrie_eveniment "FINAL" "PROPRIETARA" (stare ++ "; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=" ++ mesaj)
      return (RezultatProprietar titlu False durata stare mesaj)
    Right Nothing -> do
      let mesaj = "TIMEOUT dupa " ++ show (timeout_secunde_config config) ++ " secunde."
      putStrLn mesaj
      scrie_eveniment "FINAL" "PROPRIETARA" ("TIMEOUT; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=Timeout dupa " ++ show (timeout_secunde_config config) ++ " secunde")
      return (RezultatProprietar titlu False durata "TIMEOUT" mesaj)
    Right (Just rezultat) -> do
      scrie_eveniment "FINAL" "PROPRIETARA" ("REZULTAT; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp (durata_proprietar rezultat) ++ "; rezultat=" ++ mesaj_proprietar rezultat)
      return rezultat

executa_lista_cazuri :: ConfigRulare -> [CazProprietar] -> IO [RezultatProprietar]
executa_lista_cazuri _ [] = return []
executa_lista_cazuri config (caz:restul) = do
  rezultat <- executa_caz_proprietar_protejat config caz
  rezultate_rest <- executa_lista_cazuri config restul
  return (rezultat : rezultate_rest)

rezumat_proprietar :: [RezultatProprietar] -> String
rezumat_proprietar rezultate = rezumat_proprietar_de_la 1 rezultate

rezumat_proprietar_de_la :: Int -> [RezultatProprietar] -> String
rezumat_proprietar_de_la _ [] = ""
rezumat_proprietar_de_la numar (rezultat:restul) =
  show numar ++ ". " ++ titlu_rezultat_proprietar rezultat ++ "\n" ++
  "   Stare: " ++ stare_proprietar rezultat ++ "\n" ++
  "   Formula uniformizata: " ++ (if contradictorie_proprietar rezultat then "nesatisfiabila" else "satisfiabila") ++ "\n" ++
  "   Timp: " ++ formateaza_timp (durata_proprietar rezultat) ++ "\n" ++
  rezumat_proprietar_de_la (numar + 1) restul

determina_relatie_teorie :: [RezultatProprietar] -> String
determina_relatie_teorie [r1, r2, r3, r4]
  | not toate_au_rezultat = "Relatia nu poate fi clasificata deoarece cel putin un test nu s-a incheiat cu rezultat."
  | t_si_g_contra = "Conjectura este in contradictie cu teoria."
  | t_si_non_g_contra = "Conjectura este o consecinta a teoriei."
  | t_imp_g_contra && t_imp_non_g_contra = "Conjectura este independenta de teorie, conform celor patru teste proprietare."
  | t_imp_g_contra = "Formula T -> G este contradictorie in testul proprietar."
  | t_imp_non_g_contra = "Formula T -> not G este contradictorie in testul proprietar."
  | otherwise = "Nu se poate determina relatia: toate cele patru formule uniformizate au ramas satisfiabile."
  where
    toate_au_rezultat = all (\r -> stare_proprietar r == "REZULTAT") [r1, r2, r3, r4]
    t_imp_g_contra = contradictorie_proprietar r1
    t_imp_non_g_contra = contradictorie_proprietar r2
    t_si_g_contra = contradictorie_proprietar r3
    t_si_non_g_contra = contradictorie_proprietar r4
determina_relatie_teorie _ = "Numar invalid de teste proprietare."

determina_relatie_formula_autonoma :: [RezultatProprietar] -> String
determina_relatie_formula_autonoma [r1, r2, _, _]
  | stare_proprietar r1 /= "REZULTAT" || stare_proprietar r2 /= "REZULTAT" =
      "Nu se poate clasifica formula autonoma deoarece unul dintre testele F / not F nu s-a incheiat cu rezultat."
  | f_contra && non_f_contra =
      "Atat F, cat si not F apar nesatisfiabile; acesta ar indica o problema de transformare sau de interpretare."
  | f_contra =
      "Formula autonoma F este nesatisfiabila / contradictorie."
  | non_f_contra =
      "Negatia lui F este nesatisfiabila; formula F este valida logic."
  | otherwise =
      "Atat F, cat si not F sunt satisfiabile; formula F este contingenta sau metoda nu a gasit contradictie."
  where
    f_contra = contradictorie_proprietar r1
    non_f_contra = contradictorie_proprietar r2
determina_relatie_formula_autonoma _ = "Numar invalid de teste proprietare."

determina_relatie_proprietara :: Exemplu -> [RezultatProprietar] -> String
determina_relatie_proprietara exemplu rezultate
  | teorie_exemplu exemplu == Tautologie = determina_relatie_formula_autonoma rezultate
  | otherwise = determina_relatie_teorie rezultate

ruleaza_proprietara :: ConfigRulare -> Exemplu -> IO ()
ruleaza_proprietara config exemplu = do
  ora_start <- ora_locala_curenta
  inceput <- getCurrentTime
  scrie_eveniment "START_TOTAL" "PROPRIETARA" (titlu_exemplu exemplu ++ " | " ++ ora_start)

  sectiune "REZOLUTIA PROPRIETARA"
  putStrLn (titlu_exemplu exemplu)
  putStrLn (descriere_exemplu exemplu)
  if teorie_exemplu exemplu == Tautologie
    then putStrLn "Observatie: pentru aceasta formula autonoma, teoria folosita in cele patru teste este TAUT."
    else return ()

  rezultate <- executa_lista_cazuri config (cazuri_proprietare_pentru exemplu)
  sfarsit <- getCurrentTime
  ora_sfarsit <- ora_locala_curenta
  let durata = diffUTCTime sfarsit inceput
      relatie = determina_relatie_proprietara exemplu rezultate

  sectiune "REZUMAT PROPRIETAR"
  putStr (rezumat_proprietar rezultate)
  putStrLn ""
  putStrLn "CLASIFICARE"
  putStrLn relatie
  putStrLn ("Durata totala: " ++ formateaza_timp durata)
  scrie_eveniment "RELATIE" "PROPRIETARA" relatie
  scrie_eveniment "FINAL_TOTAL" "PROPRIETARA" ("REZULTAT; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=" ++ relatie)

-- ============================================================
-- HIBRIDA
-- ============================================================

formula_testata_hibrida :: Exemplu -> Formula
formula_testata_hibrida exemplu
  | teorie_exemplu exemplu == Tautologie = conjectura_exemplu exemplu
  | otherwise = Implicatie (teorie_exemplu exemplu) (conjectura_exemplu exemplu)

text_rezultat_hibrida :: RezultatRobinson -> String
text_rezultat_hibrida (ClauzaVida pas) =
  "A fost derivata clauza vida la pasul " ++ show pas ++ ".\n" ++
  "Concluzie: formula testata este demonstrata de metoda hibrida.\n"
text_rezultat_hibrida (SaturareFaraClauzaVida pas) =
  "Nu mai apar clauze noi dupa pasul " ++ show pas ++ ".\n" ++
  "Setul uniformizat s-a saturat fara clauza vida.\n"
text_rezultat_hibrida (LimitaDePasi pas) =
  "S-a atins limita de " ++ show pas ++ " pasi.\n" ++
  "Nu se poate trage o concluzie din aceasta rulare limitata.\n"

ruleaza_pasi_hibrida :: ConfigRulare -> Int -> Int -> Ipoteza -> Ipoteza -> IO RezultatRobinson
ruleaza_pasi_hibrida config pas pasi_ramasi toate clauze_noi
  | Set.member Set.empty toate = return (ClauzaVida pas)
  | pasi_ramasi == 0 = return (LimitaDePasi pas)
  | otherwise = do
      scrie_eveniment "PAS" "HIBRIDA" ("Pasul " ++ show pas ++ " din " ++ show (limita_pasi_config config))
      let rezolvente_brute = rezolva_ipoteza_cu_ipoteza clauze_noi toate
          rezolvente_neexistente = Set.difference rezolvente_brute toate
          rezolvente_curatate = elimina_redundante rezolvente_neexistente
          dupa_factorizare = inchide_ipoteza_la_factorizare rezolvente_curatate
          rezolvente_finale = Set.difference dupa_factorizare toate
          toate_noi = elimina_redundante (Set.union toate rezolvente_finale)
          derivari_care_dau_clauze_noi =
            filter (\d -> Set.member (derivare_rezolventa d) rezolvente_neexistente)
              (derivari_ipoteze clauze_noi toate)

      sectiune ("PASUL HIBRID " ++ show pas)
      putStrLn ("Clauze totale inaintea pasului: " ++ show (Set.size toate))
      putStrLn ("Clauze noi folosite ca frontiera: " ++ show (Set.size clauze_noi))

      subsectiune "Frontiera pasului: clauzele noi"
      putStr (afiseaza_ipoteza clauze_noi)

      subsectiune "Ipoteza curenta: toate clauzele cunoscute"
      putStr (afiseaza_ipoteza toate)

      subsectiune "Derivari care produc rezolvente care nu existau deja"
      putStr (afiseaza_derivari derivari_care_dau_clauze_noi)

      subsectiune "Rezolvente brute"
      putStr (afiseaza_ipoteza rezolvente_brute)

      subsectiune "Rezolvente care nu existau deja"
      putStr (afiseaza_ipoteza rezolvente_neexistente)

      subsectiune "Dupa eliminarea redundantelor"
      putStr (afiseaza_ipoteza rezolvente_curatate)

      subsectiune "Dupa inchiderea la factorizare"
      putStr (afiseaza_ipoteza dupa_factorizare)

      subsectiune "Rezolvente finale ale pasului"
      putStr (afiseaza_ipoteza rezolvente_finale)

      subsectiune "Toate clauzele dupa pas"
      putStr (afiseaza_ipoteza toate_noi)
      hFlush stdout

      if Set.member Set.empty rezolvente_finale
        then return (ClauzaVida pas)
        else if Set.null rezolvente_finale
          then return (SaturareFaraClauzaVida pas)
          else ruleaza_pasi_hibrida config (pas + 1) (pasi_ramasi - 1) toate_noi rezolvente_finale

executa_hibrida :: ConfigRulare -> Exemplu -> IO RezultatRobinson
executa_hibrida config exemplu = do
  let formula_testata = formula_testata_hibrida exemplu
      formula_refutata = Negatie formula_testata
      fnn = forma_normala_negatii formula_refutata
      prenex = forma_prenex formula_refutata
      skolem = skolemizeaza formula_refutata
      uniformizata = uniformizeaza_variabilele skolem
      clauze_initiale = extrage_clauze uniformizata
      clauze_initiale_extinse = inchide_ipoteza_la_factorizare clauze_initiale

  sectiune "METODA HIBRIDA"
  putStrLn (titlu_exemplu exemplu)
  putStrLn (descriere_exemplu exemplu)
  putStrLn "Metoda hibrida testeaza formula prin negare, skolemizare, uniformizare si rezolutie Robinson pe clauzele obtinute."
  putStrLn "Diferenta fata de Robinson simplu este aplicarea explicita a uniformizarii inainte de extragerea clauzelor."

  subsectiune "Teorie folosita"
  putStrLn (afiseaza_formula (teorie_exemplu exemplu))

  subsectiune "Formula / conjectura"
  putStrLn (afiseaza_formula (conjectura_exemplu exemplu))

  subsectiune "Formula testata"
  putStrLn (afiseaza_formula formula_testata)

  subsectiune "Negatia formulei testate"
  putStrLn (afiseaza_formula formula_refutata)

  subsectiune "FNN"
  putStrLn (afiseaza_formula fnn)

  subsectiune "Forma prenex"
  putStrLn (afiseaza_formula prenex)

  subsectiune "Forma Skolem"
  putStrLn (afiseaza_formula skolem)

  subsectiune "Forma uniformizata"
  putStrLn (afiseaza_formula uniformizata)

  subsectiune "Clauze extrase din forma uniformizata"
  putStr (afiseaza_ipoteza clauze_initiale)

  subsectiune "Clauze dupa factorizarea initiala"
  putStr (afiseaza_ipoteza clauze_initiale_extinse)

  if Set.member Set.empty clauze_initiale_extinse
    then return (ClauzaVida 0)
    else ruleaza_pasi_hibrida config 1 (limita_pasi_config config) clauze_initiale_extinse clauze_initiale_extinse

ruleaza_hibrida :: ConfigRulare -> Exemplu -> IO ()
ruleaza_hibrida config exemplu = do
  ora_start <- ora_locala_curenta
  inceput <- getCurrentTime
  scrie_eveniment "START_TOTAL" "HIBRIDA" (titlu_exemplu exemplu ++ " | " ++ ora_start)
  rezultat_incercare <- try (timeout (timeout_secunde_config config * 1000000) (executa_hibrida config exemplu)) :: IO (Either SomeException (Maybe RezultatRobinson))
  sfarsit <- getCurrentTime
  ora_sfarsit <- ora_locala_curenta
  let durata = diffUTCTime sfarsit inceput
  case rezultat_incercare of
    Left exceptie -> do
      let stare = if este_stack_overflow exceptie then "STACK_OVERFLOW" else "EROARE"
          mesaj = if este_stack_overflow exceptie
            then "Metoda hibrida s-a oprit din cauza depasirii stivei."
            else "Metoda hibrida s-a oprit cu eroarea: " ++ displayException exceptie
      putStrLn mesaj
      scrie_eveniment "FINAL_TOTAL" "HIBRIDA" (stare ++ "; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=" ++ mesaj)
    Right Nothing -> do
      let mesaj = "TIMEOUT dupa " ++ show (timeout_secunde_config config) ++ " secunde."
      putStrLn mesaj
      scrie_eveniment "FINAL_TOTAL" "HIBRIDA" ("TIMEOUT; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=Timeout dupa " ++ show (timeout_secunde_config config) ++ " secunde")
    Right (Just rezultat) -> do
      let stare = case rezultat of
            LimitaDePasi _ -> "LIMITA_PASI"
            _ -> "REZULTAT"
          mesaj = text_rezultat_hibrida rezultat
      sectiune "REZULTAT FINAL HIBRID"
      putStr mesaj
      putStrLn ("Durata: " ++ formateaza_timp durata)
      scrie_eveniment "FINAL_TOTAL" "HIBRIDA" (stare ++ "; stop=" ++ ora_sfarsit ++ "; durata=" ++ formateaza_timp durata ++ "; rezultat=" ++ mesaj)

-- ============================================================
-- RAPORT PE DISC
-- ============================================================

cale_raport :: String -> String -> Bool -> IO FilePath
cale_raport formula_selectata metoda_selectata formula_negata = do
  cale_executabil <- getExecutablePath
  timp <- getZonedTime
  let director_executabil = takeDirectory cale_executabil
      director_rapoarte = director_executabil </> "rapoarte_demonstrator"
      stamp = formatTime defaultTimeLocale "%Y%m%d_%H%M%S" timp
      sufix_negare = if formula_negata then "_negata" else ""
      nume_fisier = "formula_" ++ formula_selectata ++ sufix_negare ++ "_" ++ metoda_selectata ++ "_" ++ stamp ++ ".txt"
  createDirectoryIfMissing True director_rapoarte
  return (director_rapoarte </> nume_fisier)

ruleaza_cu_raport_in_fisier :: FilePath -> IO () -> IO ()
ruleaza_cu_raport_in_fisier cale actiune = do
  withFile cale WriteMode $ \handle_raport -> do
    hSetEncoding handle_raport utf8
    hSetBuffering handle_raport LineBuffering
    hDuplicateTo handle_raport stdout
    hSetEncoding stdout utf8
    hSetBuffering stdout LineBuffering
    actiune
    hFlush stdout

-- ============================================================
-- ARGUMENTE LINIE DE COMANDA
-- ============================================================

valoare_dupa_cheie :: String -> [String] -> Maybe String
valoare_dupa_cheie _ [] = Nothing
valoare_dupa_cheie cheie (arg:urmator:restul)
  | arg == cheie = Just urmator
  | otherwise = valoare_dupa_cheie cheie (urmator:restul)
valoare_dupa_cheie _ [_] = Nothing

valoare_din_egal :: String -> [String] -> Maybe String
valoare_din_egal _ [] = Nothing
valoare_din_egal cheie (arg:restul)
  | (cheie ++ "=") `isInfixOf` arg && take (length cheie + 1) arg == cheie ++ "=" =
      Just (drop (length cheie + 1) arg)
  | otherwise = valoare_din_egal cheie restul

alege_formula_din_argumente :: [String] -> String
alege_formula_din_argumente argumente =
  case valoare_dupa_cheie "--formula" argumente of
    Just valoare -> valoare
    Nothing -> case valoare_din_egal "--formula" argumente of
      Just valoare -> valoare
      Nothing -> "3"

alege_metoda_din_argumente :: [String] -> String
alege_metoda_din_argumente argumente
  | "--robinson" `elem` argumente = "robinson"
  | "--proprietara" `elem` argumente = "proprietara"
  | "--hibrida" `elem` argumente = "hibrida"
  | "--ambele" `elem` argumente = "hibrida"
  | otherwise = case valoare_dupa_cheie "--metoda" argumente of
      Just valoare -> valoare
      Nothing -> case valoare_din_egal "--metoda" argumente of
        Just valoare -> valoare
        Nothing -> "hibrida"

optiune_negata_din_argumente :: [String] -> Bool
optiune_negata_din_argumente argumente
  | "--negata" `elem` argumente = True
  | "--negate" `elem` argumente = True
  | otherwise = case valoare_dupa_cheie "--negata" argumente of
      Just "true" -> True
      Just "1" -> True
      Just "da" -> True
      _ -> case valoare_din_egal "--negata" argumente of
        Just "true" -> True
        Just "1" -> True
        Just "da" -> True
        _ -> False


data_int_pozitiv :: String -> Maybe Int
data_int_pozitiv text =
  case reads text :: [(Int, String)] of
    [(valoare, "")] | valoare > 0 -> Just valoare
    _ -> Nothing

alege_int_din_argumente :: String -> Int -> [String] -> Int
alege_int_din_argumente cheie valoare_implicita argumente =
  case valoare_dupa_cheie cheie argumente of
    Just valoare -> aplica valoare
    Nothing -> case valoare_din_egal cheie argumente of
      Just valoare -> aplica valoare
      Nothing -> valoare_implicita
  where
    aplica valoare = case data_int_pozitiv valoare of
      Just numar -> numar
      Nothing -> valoare_implicita

alege_pasi_din_argumente :: [String] -> Int
alege_pasi_din_argumente = alege_int_din_argumente "--pasi" 30

alege_timeout_din_argumente :: [String] -> Int
alege_timeout_din_argumente = alege_int_din_argumente "--timeout" 100000

ruleaza_metoda :: String -> ConfigRulare -> Exemplu -> IO ()
ruleaza_metoda "robinson" config exemplu = ruleaza_robinson config exemplu
ruleaza_metoda "proprietara" config exemplu = ruleaza_proprietara config exemplu
ruleaza_metoda "hibrida" config exemplu = ruleaza_hibrida config exemplu
ruleaza_metoda "ambele" config exemplu = ruleaza_hibrida config exemplu
ruleaza_metoda metoda _ _ = do
  putStrLn ("Metoda necunoscuta: " ++ metoda)
  putStrLn "Metode acceptate: robinson, proprietara, hibrida."

main :: IO ()
main = do
  hSetEncoding stdout utf8
  hSetEncoding stderr utf8
  hSetBuffering stdout LineBuffering
  hSetBuffering stderr LineBuffering

  argumente <- getArgs
  let formula_selectata = alege_formula_din_argumente argumente
      metoda_selectata = alege_metoda_din_argumente argumente
      formula_negata = optiune_negata_din_argumente argumente
      numar_pasi = alege_pasi_din_argumente argumente
      timeout_secunde = alege_timeout_din_argumente argumente
      config = ConfigRulare numar_pasi timeout_secunde
      exemplu_baza = selecteaza_exemplu formula_selectata
      exemplu = aplica_negarea_ceruta formula_negata exemplu_baza

  cale <- cale_raport formula_selectata metoda_selectata formula_negata
  scrie_eveniment "RAPORT" "SISTEM" ("Raport complet: " ++ cale)

  ruleaza_cu_raport_in_fisier cale $ do
    sectiune "DEMONSTRATOR DE TEOREME"
    putStrLn ("Raport complet scris in: " ++ cale)
    putStrLn ("Formula selectata: " ++ id_exemplu exemplu_baza ++ " - " ++ titlu_exemplu exemplu_baza)
    putStrLn ("Formula/conjectura negata inainte de test: " ++ (if formula_negata then "DA" else "NU"))
    putStrLn ("Formula efectiva/conjectura efectiva: " ++ afiseaza_formula (conjectura_exemplu exemplu))
    putStrLn ("Metoda selectata: " ++ metoda_selectata)
    putStrLn ("Numar maxim de pasi Robinson/hibrida: " ++ show (limita_pasi_config config))
    putStrLn ("Timp maxim de rulare: " ++ show (timeout_secunde_config config) ++ " secunde")

    ruleaza_metoda metoda_selectata config exemplu

  scrie_eveniment "RAPORT_FINAL" "SISTEM" ("Raport complet salvat: " ++ cale)
