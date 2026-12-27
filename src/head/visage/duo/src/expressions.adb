with Profil, Controle;
package body Expressions is
   function V (K : Integer) return Integer is
   begin
      return Integer (Profil.Donnees (K));
   end V;

   function Borne (N, L, U : Integer) return Integer is
   begin
      if N < L then return L; elsif N > U then return U; end if;
      return N;
   end Borne;

   function Repos return Pose is
   begin
      return (V (9) - 42, V (10) - 30, V (7), V (11), 0, 0, 0, 0, 0, 0, 0);
   end Repos;

   function Valide (T : Trame) return Boolean is
      function Champ (I, Max : Integer) return Boolean is
      begin
         return abs (Integer (T (I)) - 128) <= Max;
      end Champ;
   begin
      return Champ (0, 42) and Champ (1, 30) and Champ (2, 12)
        and Integer (T (3)) <= 100 and Champ (4, 16)
        and Champ (5, 24) and Champ (6, 18)
        and Champ (7, 24) and Champ (8, 24) and Champ (9, 28)
        and Integer (T (10)) <= 100;
   end Valide;

   function Decoder (T : Trame) return Pose is
      function D (K : Integer) return Integer is
      begin
         return Integer (T (K)) - 128;
      end D;
   begin
      return (D (0), D (1), Borne (V (7) + D (2), 3, V (6) - 2),
              Integer (T (3)), D (4), D (5), D (6), D (7), D (8), D (9),
              Integer (T (10)));
   end Decoder;

   --  Le coin externe correspond a J = 0 sur les deux dalles.
   function Decalage (J, Largeur, Amplitude : Integer) return Integer is
   begin
      if Amplitude = 0 then return 0; end if;
      return Amplitude * (Largeur - 1 - 2 * J) / (Largeur - 1);
   end Decalage;

   procedure Sourcil (P : in Pose; J, L, U : in Integer;
                      Haut, Bas : out Integer) is
      D : constant Integer := Borne
        (P.Sourcil_Y + Decalage (J, V (14), P.Pente), 2 - L, V (4) + 4 - U);
   begin
      Haut := L + D;
      Bas := U + D;
   end Sourcil;

   function Largeur_Bouche (P : Pose) return Integer is
      W : constant Integer := Borne
        (V (15) + Borne (P.Sourire, 0, 28) / 2, 64, 152);
   begin
      --  39 colonnes visibles, 45 masquees par le demi-nez.
      return (W * (100 - P.Arrondi) + 39 * P.Arrondi + 50) / 100;
   end Largeur_Bouche;

   --  Demi-hauteur du cercle, racine entiere sans flottants sur AVR.
   function Arc (Rayon, X : Integer) return Integer is
      N : constant Integer := Rayon * Rayon - X * X;
      L : Integer := 0;
      U : Integer := Rayon + 1;
      M : Integer;
   begin
      while L + 1 < U loop
         M := (L + U) / 2;
         if M * M <= N then L := M; else U := M; end if;
      end loop;
      return L;
   end Arc;

   procedure Bouche (P : in Pose; J, Largeur : in Integer;
                     Haut, Bas, Demi_Joint : out Integer) is
      X : constant Integer := (45 + J) * 100 / (44 + Largeur);
      Courbe : constant Integer := (X * X + 50) / 100;
      D : constant Integer := -P.Sourire * Courbe / 100;
      L : constant Integer := Controle.Bord (168, J, Largeur);
      U : constant Integer := Controle.Bord (169, J, Largeur);
      H : Integer := Borne (L + D + P.Lev_Sup * (100 - X) / 100, 8, 214);
      B : Integer := Borne (U + D + P.Lev_Inf * (100 - X) / 100, 8, 214);
      R : constant Integer := P.Arrondi;
      DX, Centre, Ext, Interieur : Integer;
      function Melange (A, Z : Integer) return Integer is
      begin
         return (A * (100 - R) + Z * R + 50) / 100;
      end Melange;
   begin
      if B < H then H := (H + B) / 2; B := H;
      elsif B - H > 84 then H := (H + B - 84) / 2; B := H + 84;
      end if;
      if R = 0 then
         Haut := H; Bas := B; Demi_Joint := 1;
      else
         DX := 45 + (39 * J + Largeur / 2) / Largeur;
         --  A X >= 45, la demi-hauteur ne depasse pas 70 pixels.
         Centre := Borne
           ((V (168) + V (169) + P.Lev_Sup + P.Lev_Inf) / 2 - 12, 80, 142);
         Ext := Arc (84, DX);
         Interieur := Borne (63 + (P.Lev_Inf - P.Lev_Sup) / 2, 39, 73);
         Haut := Melange (H, Centre - Ext);
         Bas := Melange (B, Centre + Ext);
         if DX >= Interieur then
            Demi_Joint := 1 - (2 * R + 50) / 100;
         else
            Demi_Joint := Melange (1, Arc (Interieur, DX));
         end if;
      end if;
   end Bouche;
end Expressions;
