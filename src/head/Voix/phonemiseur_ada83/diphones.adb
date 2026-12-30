--  SPDX-License-Identifier: GPL-2.0-only
with Phonemiseur; use Phonemiseur;
package body Diphones is
   procedure Former (S : Liste_Sons; D : in out Plan) is
      Precedent : Rang := 0;
      procedure Ajouter (Courant : Rang) is
      begin
         if Precedent /= 0 or Courant /= 0 then
            D.Long := D.Long + 1;
            D.Elt (D.Long) := (Precedent, Courant);
         end if;
         Precedent := Courant;
      end Ajouter;
   begin
      D.Long := 0;
      for I in 1 .. S.Long loop
         if Genre (S.Elt (I).P) /= Pause then
            Ajouter (I);
         elsif S.Elt (I).Duree > 0 then
            Ajouter (0);
         end if;
      end loop;
      Ajouter (0);
   end Former;

   function Nom (S : Liste_Sons; P : Paire) return String is
      function Symbole (I : Rang) return String is
      begin
         if I = 0 then return "_"; end if;
         return Phonemiseur.Nom (S.Elt (I).P);
      end Symbole;
   begin
      return Symbole (P.Gauche) & "-" & Symbole (P.Droite);
   end Nom;
end Diphones;
