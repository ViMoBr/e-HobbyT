--  SPDX-License-Identifier: GPL-2.0-only
--  Une ligne de texte sur l'entree standard, une ligne de phonemes en sortie.
with Text_IO; use Text_IO;
with Textes, Phonemiseur; use Phonemiseur;
procedure Ecrire_Phonemes is
   Ligne : String (1 .. 2000);
   Long  : Natural;
   T : Textes.Texte;
   R : Liste_Phonemes;
begin
   Charger ("regles.fr");
   while not End_Of_File loop
      Get_Line (Ligne, Long);
      Textes.Vider (T);
      Textes.Decoder (Ligne (1 .. Long), T, True);
      Phonetiser (T, R);
      for I in 1 .. R.Long loop
         if I > 1 then Put (' '); end if;
         Put (Nom (R.Elt (I)));
      end loop;
      New_Line;
   end loop;
exception
   when Regle_Invalide =>
      Put_Line ("regles.fr, ligne" & Natural'Image (Ligne_Fautive) & " : regle invalide");
end Ecrire_Phonemes;
