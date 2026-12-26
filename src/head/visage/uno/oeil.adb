package body Oeil is
   type Ordonnee is range 0 .. 63;
   for Ordonnee'Size use 8;
   type Bord is array (Colonne) of Ordonnee;
   pragma Pack (Bord);
   Haut, Bas : Bord;
   X_Iris, Y_Iris, Rayon_Carre : Integer;

   --  Coordonnees en huitiemes de pixel. Subdivision en 16 intervalles.
   function Cubique (A, B, C, D, T : Integer) return Integer is
      E : Integer;

      function Inter (U, V : Integer) return Integer is
      begin
         return (U * (16 - T) + V * T + 8) / 16;
      end Inter;
   begin
      E := Inter (B, C);
      return Inter (Inter (Inter (A, B), E), Inter (E, Inter (C, D)));
   end Cubique;

   function Echelle (N : Integer) return Integer is
   begin
      if N < 0 then
         return - ((4 * (abs N) + 1) / 3);
      end if;
      return (4 * N + 1) / 3;
   end Echelle;

   procedure Preparer (Face : in Cote; P : in Pose) is
      --  Modele 2.2 initial, projete par 4/3. Coin externe puis interne.
      --  X = 4,67 et 74. Y = 35 +/- 4/3 * inclinaison.
      Y0 : constant Integer := 280 + Echelle (8 * P.Inclinaison);
      Y3 : constant Integer := 560 - Y0;
      --  En haut, les deux poignees glissent vers celles du bas.
      --  A 100 % les deux cubiques ont exactement les memes controles.
      H1 : constant Integer := Y0 + 28 - (87 * (100 - P.Fermeture) + 12) / 25;
      H2 : constant Integer := Y3 + 28 + (128 * P.Fermeture + 50) / 100;
      X_A : Integer := 37;
      H_A : Integer := Y0;
      B_A : Integer := Y0;
      X_B, H_B, B_B, X, I, R : Integer;
      C : Integer := 5;

      function Entre (A, B : Integer) return Ordonnee is
         V : constant Integer := A + (B - A) * (X - X_A) / (X_B - X_A);
      begin
         return Ordonnee (V / 8);
      end Entre;
   begin
      X_Iris := 39 + Echelle (P.Regard_X);
      if Face = Droite then
         X_Iris := 40 + Echelle (P.Regard_X);
      end if;
      Y_Iris := 35 + Echelle (P.Regard_Y);
      R := Echelle (9 + P.Dilatation);
      Rayon_Carre := R * R;

      --  Le modele initial donne les memes abscisses aux deux paupieres.
      --  X augmente strictement. On echantillonne au centre de la colonne.
      for T in 1 .. 16 loop
         X_B := Cubique (37, 101, 528, 592, T);
         H_B := Cubique (Y0, H1, H2, Y3, T);
         B_B := Cubique (Y0, Y0 + 28, Y3 + 156, Y3, T);
         while C <= 73 and then 8 * C + 4 <= X_B loop
            X := 8 * C + 4;
            I := C;
            if Face = Droite then
               I := 79 - C;
            end if;
            Haut (I) := Entre (H_A, H_B);
            Bas  (I) := Entre (B_A, B_B);
            C := C + 1;
         end loop;
         X_A := X_B;
         H_A := H_B;
         B_A := B_B;
      end loop;
      --  Colonnes hors de l'oeil. Les bornes inversees signifient vide.
      for J in Colonne loop
         if J < 5 or J > 74 or (Face = Gauche and J = 74)
           or (Face = Droite and J = 5)
         then
            Haut (J) := 63;
            Bas (J) := 0;
         end if;
      end loop;
   end Preparer;

   procedure Dessiner (Y : in Rangee; Pixels : out Ligne) is
      DY : constant Integer := Y - Y_Iris;
      DY2 : constant Integer := DY * DY;
      Ref_Y2 : constant Integer := (DY + 6) * (DY + 6);
      DX, D2, H, B : Integer;
   begin
      for X in Colonne loop
         H := Integer (Haut (X));
         B := Integer (Bas (X));
         if Y < H - 1 or Y > B + 1 then
            Pixels (X) := Peau;
         elsif Y <= H or Y >= B then
            Pixels (X) := Trait;
         else
            DX := X - X_Iris;
            D2 := DX * DX + DY2;
            if Ref_Y2 + (DX + 6) * (DX + 6) <= 18 then
               Pixels (X) := Reflet;
            elsif D2 <= Rayon_Carre then
               Pixels (X) := Pupille;
            elsif D2 <= 19 * 19 then
               Pixels (X) := Iris;
            elsif D2 <= 23 * 23 then
               Pixels (X) := Anneau;
            else
               Pixels (X) := Blanc;
            end if;
         end if;
      end loop;
   end Dessiner;
end Oeil;
