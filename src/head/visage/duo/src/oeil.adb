with Profil, Controle;
package body Oeil is
   X_Iris, Y_Iris, Sens, Externe, Interne, Prunelle, Brillant : Integer;

   function V (K : Integer) return Integer is
   begin
      return Integer (Profil.Donnees (K));
   end V;

   procedure Configurer is
   begin
      Sens := 1;
      if V (1) = 1 then Sens := -1; end if;
      X_Iris := V (3) / 2 + Sens * (V (9) - 42);
      Y_Iris := 78 + V (10) - 30;
      Externe := V (5) * V (5);
      Interne := V (6) * V (6);
      Prunelle := V (7) * V (7);
      Brillant := V (8) * V (8);
   end Configurer;

   procedure Calculer (J, Fermeture, Avant : in Integer;
                       Complet : in Boolean; S : out Segment) is
      W : constant Integer := V (3);
      T : constant Integer := Controle.Bord (36, J, W);
      B : constant Integer := Controle.Bord (37, J, W);
      H : constant Integer := T + ((B - T) * Fermeture + 50) / 100;
      A, L, U : Integer;
   begin
      --  Chaque installation ecrit toutes les colonnes, meme si le taux
      --  de fermeture est inchange. Aucun cache de colonnes en SRAM.
      if Complet then
         L := H - 1;
         U := B + 1;
      else
         A := T + ((B - T) * Avant + 50) / 100;
         if A < H then
            L := A - 1; U := H;
         elsif H < A then
            L := H - 1; U := A;
         else
            L := 1; U := 0;
         end if;
      end if;
      S := (H, B, Sens * (J - X_Iris), L, U);
   end Calculer;

   function Couleur (S : Segment; Y : Integer) return Teinte is
      DX : constant Integer := S.DX;
      DY : constant Integer := Y - Y_Iris;
      D2 : Integer;
   begin
      if Y < S.Haut - 1 then return Peau; end if;
      if Y <= S.Haut or Y >= S.Bas then return Trait; end if;
      --  Ne jamais elever au carre une distance hors de l'iris maximal.
      if abs DX > 49 or abs DY > 49 then return Blanc; end if;
      D2 := DX * DX + DY * DY;
      if D2 > Externe then return Blanc; end if;
      if Brillant > 0 and then
        (DX + 10) * (DX + 10) + (DY + 11) * (DY + 11) <= Brillant then
         return Reflet;
      end if;
      if D2 <= Prunelle then return Pupille; end if;
      if D2 <= Interne then return Iris; end if;
      return Anneau;
   end Couleur;
end Oeil;
