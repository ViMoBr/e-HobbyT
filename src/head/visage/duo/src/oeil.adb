with Profil, Controle, Expressions;
package body Oeil is
   X_Iris, Y_Iris, Sens, Externe, Interne, Prunelle, Brillant : Integer;

   function V (K : Integer) return Integer is
   begin
      return Integer (Profil.Donnees (K));
   end V;

   procedure Configurer (P : Expressions.Pose) is
   begin
      Sens := 1;
      if V (1) = 1 then Sens := -1; end if;
      X_Iris := V (3) / 2 + Sens * P.X;
      Y_Iris := 78 + P.Y;
      Externe := V (5) * V (5);
      Interne := V (6) * V (6);
      Prunelle := P.Rayon * P.Rayon;
      Brillant := V (8) * V (8);
   end Configurer;

   procedure Calculer (J : in Integer; P, Avant : in Expressions.Pose;
                       Complet : in Boolean; S : out Segment) is
      W : constant Integer := V (3);
      T : constant Integer := Controle.Bord (36, J, W);
      B : constant Integer := Controle.Bord (37, J, W);
      DX : constant Integer := Sens * (J - X_Iris);
      Ancien_DX : constant Integer := DX + P.X - Avant.X;
      H, Bas, A, Ancien_Bas, L, U : Integer;
      Iris_Modifie : constant Boolean :=
        (P.X /= Avant.X or P.Y /= Avant.Y or P.Rayon /= Avant.Rayon)
        and (abs DX <= V (5) or abs Ancien_DX <= V (5));
      function Translation (Angle : Integer) return Integer is
         D : constant Integer := Expressions.Decalage (J, W, Angle);
      begin
         if T + D < 8 then return 8 - T;
         elsif B + D > 135 then return 135 - B;
         else return D;
         end if;
      end Translation;
   begin
      Bas := B + Translation (P.Inclinaison);
      H := Bas - (B - T) + ((B - T) * P.Fermeture + 50) / 100;
      if Complet then
         L := H - 1; U := Bas + 1;
      else
         Ancien_Bas := B + Translation (Avant.Inclinaison);
         A := Ancien_Bas - (B - T) + ((B - T) * Avant.Fermeture + 50) / 100;
         if Ancien_Bas /= Bas or Iris_Modifie then
            L := H - 1; U := Bas + 1;
            if A < H then L := A - 1; end if;
            if Ancien_Bas > Bas then U := Ancien_Bas + 1; end if;
         elsif A < H then L := A - 1; U := H;
         elsif H < A then L := H - 1; U := A;
         else L := 1; U := 0;
         end if;
      end if;
      S := (H, Bas, DX, L, U);
   end Calculer;

   function Couleur (S : Segment; Y : Integer) return Teinte is
      DX : constant Integer := S.DX;
      DY : constant Integer := Y - Y_Iris;
      D2 : Integer;
   begin
      if Y < S.Haut - 1 or Y > S.Bas + 1 then return Peau; end if;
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
