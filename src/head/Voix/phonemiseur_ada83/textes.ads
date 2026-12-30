--  SPDX-License-Identifier: GPL-2.0-only
--  Textes en Latin-1 sur 8 bits, independants du type Character d'Ada 83
--  (limite a l'ASCII par la norme). Seul Decoder suppose que le compilateur
--  livre les octets 128 .. 255 dans un String, comme le font GNAT et Text_IO.
package Textes is
   type Lettre is range 0 .. 255;
   for Lettre'Size use 8;
   type Suite is array (Positive range <>) of Lettre;

   Max_Texte : constant := 6000;
   subtype Longueur is Natural range 0 .. Max_Texte;
   type Texte is record
      Long : Longueur := 0;
      Car  : Suite (1 .. Max_Texte);
   end record;
   Texte_Trop_Long : exception;

   Espace : constant Lettre := 32;
   Tab    : constant Lettre := 9;

   function L (C : Character) return Lettre;
   function Est_Blanc (C : Lettre) return Boolean;
   function Minuscule (C : Lettre) return Lettre;

   procedure Vider (T : in out Texte);
   procedure Ajouter (T : in out Texte; C : Lettre);
   procedure Ajouter (T : in out Texte; S : Suite);

   --  UTF-8 vers Latin-1. Un octet isole non valide est pris tel quel,
   --  donc un fichier deja en Latin-1 passe aussi. Avec Typographie,
   --  apostrophes courbes, guillemets, tirets longs, oe lie et lettres
   --  accentuees etrangeres sont ramenes a ce que les regles connaissent.
   procedure Decoder (S : String; T : in out Texte; Typographie : Boolean);
end Textes;
