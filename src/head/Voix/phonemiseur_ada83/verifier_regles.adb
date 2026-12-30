--  SPDX-License-Identifier: GPL-2.0-only
--  Controle de non-regression : chaque ligne "texte -> phonemes" de
--  controle.fr doit etre retrouvee. A relancer apres tout ajout de regle.
with Text_IO; use Text_IO;
with Textes, Phonemiseur; use Phonemiseur;
procedure Verifier_Regles is
   F : File_Type;
   Ligne : String (1 .. 2000);
   Obtenu : String (1 .. 2000);
   Long, Fleche, Lo : Natural;
   T : Textes.Texte;
   R : Liste_Phonemes;
   Justes, Total, Nr, Nf, Np : Natural := 0;

   procedure Mettre (S : String) is
   begin
      Obtenu (Lo + 1 .. Lo + S'Length) := S;
      Lo := Lo + S'Length;
   end Mettre;

   --  Phonemes attendus, espaces en trop retires.
   function Attendu (S : String) return String is
      A : String (1 .. S'Length);
      N : Natural := 0;
   begin
      for I in S'Range loop
         if S (I) /= ' ' and S (I) /= ASCII.HT then
            if N > 0 and then I > S'First
              and then (S (I - 1) = ' ' or S (I - 1) = ASCII.HT)
            then
               N := N + 1;
               A (N) := ' ';
            end if;
            N := N + 1;
            A (N) := S (I);
         end if;
      end loop;
      return A (1 .. N);
   end Attendu;
begin
   Charger ("regles.fr");
   Compter (Nr, Nf, Np);
   Put_Line (Natural'Image (Nr) & " regles," & Natural'Image (Nf) & " filtres,"
             & Natural'Image (Np) & " symboles");
   Open (F, In_File, "controle.fr");
   while not End_Of_File (F) loop
      Get_Line (F, Ligne, Long);
      Fleche := 0;
      for I in 1 .. Long - 1 loop
         if Ligne (I) = '-' and Ligne (I + 1) = '>' then Fleche := I; end if;
      end loop;
      if Fleche > 1 and Ligne (1) /= '#' then
         Textes.Vider (T);
         Textes.Decoder (Attendu (Ligne (1 .. Fleche - 1)), T, True);
         Phonetiser (T, R);
         Lo := 0;
         for I in 1 .. R.Long loop
            if I > 1 then Mettre (" "); end if;
            Mettre (Nom (R.Elt (I)));
         end loop;
         Total := Total + 1;
         if Obtenu (1 .. Lo) = Attendu (Ligne (Fleche + 2 .. Long)) then
            Justes := Justes + 1;
         else
            Put_Line (Ligne (1 .. Long));
            Put_Line ("   obtenu : " & Obtenu (1 .. Lo));
         end if;
      end if;
   end loop;
   Close (F);
   Put_Line (Natural'Image (Justes) & " cas justes sur" & Natural'Image (Total));
exception
   when Regle_Invalide =>
      Put_Line ("regles.fr, ligne" & Natural'Image (Ligne_Fautive) & " : regle invalide");
end Verifier_Regles;
