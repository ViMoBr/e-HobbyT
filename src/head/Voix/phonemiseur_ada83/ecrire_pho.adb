--  SPDX-License-Identifier: GPL-2.0-only
--  Texte sur l'entree standard, fichier .pho (format MBROLA) en sortie :
--  phoneme, duree en ms, puis couples position % et frequence en Hz.
with Text_IO; use Text_IO;
with Textes, Phonemiseur; use Phonemiseur;
procedure Ecrire_Pho is
   Voix_Hz : constant := 115;            --  hauteur moyenne
   Debit   : constant := 115;            --  % des durees de Cicero
   Ligne : String (1 .. 2000);
   Long  : Natural;
   T : Textes.Texte;
   R : Liste_Phonemes;
   S : Liste_Sons;
begin
   Charger ("regles.fr");
   while not End_Of_File loop
      Get_Line (Ligne, Long);
      Textes.Vider (T);
      Textes.Decoder (Ligne (1 .. Long), T, True);
      Phonetiser (T, R);
      Prosodier (R, S);
      for I in 1 .. S.Long loop
         if Genre (S.Elt (I).P) = Pause then Put ('_');
         else Put (Nom (S.Elt (I).P)); end if;
         Put (Natural'Image (S.Elt (I).Duree * Debit / 100));
         for J in 1 .. S.Elt (I).Nb_Points loop
            Put (Natural'Image (S.Elt (I).Points (J).Position));
            Put (Natural'Image (S.Elt (I).Points (J).Hauteur * Voix_Hz / 100));
         end loop;
         New_Line;
      end loop;
   end loop;
exception
   when Regle_Invalide =>
      Put_Line ("; regles.fr, ligne" & Natural'Image (Ligne_Fautive) & " : regle invalide");
end Ecrire_Pho;
