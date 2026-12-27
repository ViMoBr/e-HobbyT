with Profil;
package body Controle is
   function Valide (A : Profil.Tableau) return Boolean is
      function V (K : Integer) return Integer is
      begin
         return Integer (A (K));
      end V;
      function Entre (X, Min, Max : Integer) return Boolean is
      begin
         return X >= Min and X <= Max;
      end Entre;
      function Paire (I, Min, Max, Ecart : Integer) return Boolean is
      begin
         return V (I) >= Min and V (I) <= V (I + 1) and V (I + 1) <= Max
           and V (I + 1) - V (I) <= Ecart;
      end Paire;
   begin
      if V (0) /= 1 or V (1) > 1 or not Entre (V (3), 144, 208)
        or not Entre (V (2) + V (3) / 2, 144, 194)
        or V (2) + V (3) > 320 or not Entre (V (4), 50, 102)
        or not Entre (V (5), 24, 49) or not Entre (V (6), 19, V (5))
        or not Entre (V (7), 3, V (6) - 2) or V (8) > 8
        or V (9) > 84 or V (10) > 60 or V (11) > 100 or V (12) > 8
        or V (12) = 1 or not Entre (V (14), 144, 224)
        or V (13) < 4 or V (13) + V (14) > 316
        or not Entre (V (15), 64, 152) then
         return False;
      end if;
      for K in 0 .. 32 loop
         if not Paire (36 + 2 * K, 8, 135, 80)
           or not Paire (102 + 2 * K, 3, V (4) + 4, 28)
           or not Paire (168 + 2 * K, 12, 209, 84) then
            return False;
         end if;
      end loop;
      return True;
   end Valide;

   function Bord (Base, J, Largeur : Integer) return Integer is
      T : constant Integer := J * 32 + 16;
      I : constant Integer := Base + 2 * (T / Largeur);
      R : constant Integer := T mod Largeur;
      A : constant Integer := Integer (Profil.Donnees (I));
      B : constant Integer := Integer (Profil.Donnees (I + 2));
   begin
      --  Somme convexe. Max 208*135+104, 224*106+112 ou 152*209+76.
      return (A * (Largeur - R) + B * R + Largeur / 2) / Largeur;
   end Bord;
end Controle;
