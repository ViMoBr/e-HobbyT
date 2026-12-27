with Profil;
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
      return (V (9) - 42, V (10) - 30, V (7), V (11), 0, 0, 0, 0, 0, 0);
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
        and Champ (7, 24) and Champ (8, 24) and Champ (9, 28);
   end Valide;

   function Decoder (T : Trame) return Pose is
      function D (K : Integer) return Integer is
      begin
         return Integer (T (K)) - 128;
      end D;
   begin
      return (D (0), D (1), Borne (V (7) + D (2), 3, V (6) - 2),
              Integer (T (3)), D (4), D (5), D (6), D (7), D (8), D (9));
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

   procedure Bouche (P : in Pose; J, L, U : in Integer;
                     Haut, Bas : out Integer) is
      --  Abscisse normalisee incluant le demi-nez, amplitude de 0 a 100.
      X : constant Integer := (45 + J) * 100 / (44 + V (15));
      Courbe : constant Integer := (X * X + 50) / 100;
      D : constant Integer := -P.Sourire * Courbe / 100;
      H : Integer := Borne (L + D + P.Lev_Sup * (100 - X) / 100, 8, 214);
      B : Integer := Borne (U + D + P.Lev_Inf * (100 - X) / 100, 8, 214);
   begin
      if B < H then H := (H + B) / 2; B := H;
      elsif B - H > 84 then H := (H + B - 84) / 2; B := H + 84;
      end if;
      Haut := H;
      Bas := B;
   end Bouche;
end Expressions;
