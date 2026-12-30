--  SPDX-License-Identifier: GPL-2.0-only
--  Texte francais vers phonemes, durees et melodie. Adaptation Ada 83 du
--  moteur de Cicero TTS, Copyright 2003-2008 Nicolas Pitre et Stephane
--  Doyon, GPL v2. Les regles restent dans leur fichier (regles.fr).
with Textes; use Textes;
package Phonemiseur is
   Max_Phonemes : constant := 60;
   type Phoneme is range 1 .. Max_Phonemes;
   type Nature is (Voyelle, Consonne, Pause);

   Max_Sons : constant := 4000;
   type Suite_Phonemes is array (Positive range <>) of Phoneme;
   type Liste_Phonemes is record
      Long : Natural := 0;
      Elt  : Suite_Phonemes (1 .. Max_Sons);
   end record;

   --  Position en % de la duree, hauteur en % de la voix moyenne.
   type Point is record
      Position, Hauteur : Natural := 0;
   end record;
   type Suite_Points is array (1 .. 4) of Point;
   type Son is record
      P         : Phoneme := 1;
      Duree     : Natural := 0;          --  millisecondes, avant debit
      Nb_Points : Natural := 0;
      Points    : Suite_Points;
   end record;
   type Suite_Sons is array (Positive range <>) of Son;
   type Liste_Sons is record
      Long : Natural := 0;
      Elt  : Suite_Sons (1 .. Max_Sons);
   end record;

   Regle_Invalide, Trop_De_Sons : exception;
   Ligne_Fautive : Natural := 0;         --  renseignee avec Regle_Invalide

   procedure Charger (Nom_Fichier : String);
   procedure Phonetiser (T : Texte; R : in out Liste_Phonemes);
   procedure Prosodier (R : Liste_Phonemes; S : in out Liste_Sons);

   function Nom (P : Phoneme) return String;      --  notation SAMPA
   function Genre (P : Phoneme) return Nature;
   function Lettres_Ignorees return Natural;      --  sans regle, au total

   procedure Compter (Regles, Filtres, Symboles : out Natural);
end Phonemiseur;
