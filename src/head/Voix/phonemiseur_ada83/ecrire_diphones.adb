--  SPDX-License-Identifier: GPL-2.0-only
--  Une ligne par enonce, un espace entre diphones. Inventaire acoustique.
with Text_IO; use Text_IO;
with Textes, Diphones, Phonemiseur; use Phonemiseur;
procedure Ecrire_Diphones is
   Ligne : String (1 .. 2001);
   Long  : Natural;
   T : Textes.Texte;
   R : Liste_Phonemes;
   S : Liste_Sons;
   D : Diphones.Plan;
   Ligne_Trop_Longue : exception;
begin
   Charger ("regles.fr");
   while not End_Of_File loop
      Get_Line (Ligne, Long);
      if Long = Ligne'Length then raise Ligne_Trop_Longue; end if;
      Textes.Vider (T);
      Textes.Decoder (Ligne (1 .. Long), T, True);
      Phonetiser (T, R);
      Prosodier (R, S);
      Diphones.Former (S, D);
      for I in 1 .. D.Long loop
         if I > 1 then Put (' '); end if;
         Put (Diphones.Nom (S, D.Elt (I)));
      end loop;
      New_Line;
   end loop;
end Ecrire_Diphones;
