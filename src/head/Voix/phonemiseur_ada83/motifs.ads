--  SPDX-License-Identifier: GPL-2.0-only
--  Comparateur de contextes : le sous-ensemble d'expressions regulieres
--  employe par les regles de Cicero, compile en graphe puis parcouru avec
--  retour arriere.
--    x  .  [abc] [^a-z]  \d \D \s  \x litteral  _ (espace)  \_ (souligne)
--    (..) (?:..)  |  ? * + {n} {n,} {n,m}  \1 .. \9  ^  $
--    (?=..) (?!..) (?<=..) (?<!..)
with Textes; use Textes;
package Motifs is
   type Motif is private;
   Vide : constant Motif;               --  reconnait toujours, sans avancer

   Motif_Invalide, Tables_Pleines : exception;
   procedure Compiler (Source : Suite; M : out Motif);

   --  T'First joue le role de ^ et T'Last celui de $.
   Trouve_Fin : Natural;                --  premiere position non consommee
   function Reconnait (M : Motif; T : Suite; Depart : Positive) return Boolean;
   procedure Chercher (M : Motif; T : Suite;
                       Trouve : out Boolean; Debut, Apres : out Positive);

   --  Groupes de la derniere reconnaissance reussie (Debut > Fin si vide).
   Max_Groupes : constant := 12;
   subtype Numero_Groupe is Positive range 1 .. Max_Groupes;
   procedure Groupe (N : Numero_Groupe; Debut : out Positive; Fin : out Natural);

   function Noeuds_Utilises return Natural;
private
   type Motif is new Natural;
   Vide : constant Motif := 0;
end Motifs;
