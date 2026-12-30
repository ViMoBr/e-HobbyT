--  SPDX-License-Identifier: GPL-2.0-only
with Phonemiseur;
package Diphones is
   --  Indices dans la Liste_Sons d'origine. Le rang 0 symbolise le
   --  silence acoustique. Les pauses et leurs durees restent dans S.
   subtype Rang is Natural range 0 .. Phonemiseur.Max_Sons;
   type Paire is record
      Gauche, Droite : Rang;
   end record;
   type Suite_Paires is array (Positive range <>) of Paire;
   type Plan is record
      Long : Natural := 0;
      Elt  : Suite_Paires (1 .. Phonemiseur.Max_Sons + 1);
   end record;
   procedure Former (S : Phonemiseur.Liste_Sons; D : in out Plan);
   function Nom (S : Phonemiseur.Liste_Sons; P : Paire) return String;
end Diphones;
