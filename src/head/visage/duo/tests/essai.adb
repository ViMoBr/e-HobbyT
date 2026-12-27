with Profil, Controle, Oeil, Expressions;
procedure Essai is
   use Oeil;
   A : Profil.Tableau := Profil.Donnees;
   W : constant Integer := Integer (A (3));
   F : constant Integer := Integer (A (11));
   S, Ref : Segment;
   C : Teinte;
   type Colonne is array (0 .. 143) of Teinte;
   Ecran : Colonne;
   Nb, Blancs, Prunelles, K, L, U, Joint, Largeur : Integer;
   P, Avant : Expressions.Pose;
   T : Expressions.Trame := (0 .. 9 => 128, 10 => 0);
   procedure Exiger (OK : Boolean) is
   begin
      if not OK then raise Program_Error; end if;
   end Exiger;
begin
   Exiger (Controle.Valide (A));
   A (3) := 255;
   Exiger (not Controle.Valide (A));
   T (3) := 0;
   Exiger (Expressions.Valide (T));
   T (10) := 101;
   Exiger (not Expressions.Valide (T));
   T (10) := 0;
   T (0) := 171;
   Exiger (not Expressions.Valide (T));
   T (0) := 128;
   P := Expressions.Repos;
   Configurer (P);
   Nb := 0; Blancs := 0; Prunelles := 0;
   for J in 0 .. W - 1 loop
      --  Pose initiale, y compris si la fermeture precedente vaut deja F.
      P := Expressions.Repos;
      Configurer (P);
      Calculer (J, P, P, True, S);
      Exiger (S.Premier = S.Haut - 1 and S.Dernier = S.Bas + 1);
      Exiger (S.Premier >= 0 and S.Dernier <= 143 and S.Premier <= S.Dernier);
      Ecran := (0 .. 143 => Peau);
      for Y in S.Premier .. S.Dernier loop
         C := Couleur (S, Y);
         Ecran (Y) := C;
         Nb := Nb + 1;
         if C = Blanc then Blancs := Blancs + 1; end if;
         if C = Pupille then Prunelles := Prunelles + 1; end if;
      end loop;
      Avant := P;
      for I in 0 .. 205 loop
         if I <= 200 then
            K := 100 - abs (100 - I);
            P.Fermeture := K;
         elsif I = 205 then
            P := Expressions.Repos;
         else
            if I mod 2 = 0 then K := -1; else K := 1; end if;
            P.X := 42 * K;
            P.Y := -30 * K;
            P.Rayon := 12 + K * 7;
            P.Inclinaison := 16 * K;
            P.Fermeture := (I - 201) * 30;
         end if;
         Configurer (P);
         Calculer (J, P, Avant, False, S);
         Calculer (J, P, P, True, Ref);
         for Y in S.Premier .. S.Dernier loop
            Ecran (Y) := Couleur (S, Y);
         end loop;
         for Y in Ecran'Range loop
            if Y < Ref.Premier or Y > Ref.Dernier then
               Exiger (Ecran (Y) = Peau);
            else
               Exiger (Ecran (Y) = Couleur (Ref, Y));
            end if;
         end loop;
         Avant := P;
      end loop;
   end loop;
   for I in -1 .. 1 loop
      P.Sourcil_Y := 24 * I; P.Pente := 18 * I;
      P.Sourire := 28 * I; P.Lev_Sup := -24 * I; P.Lev_Inf := 24 * I;
      for J in 0 .. Integer (A (14)) - 1 loop
         Expressions.Sourcil (P, J, 3, 31, L, U);
         Exiger (L >= 2 and U <= Integer (A (4)) + 4 and U - L = 28);
      end loop;
      for R in 0 .. 100 loop
         P.Arrondi := R;
         Largeur := Expressions.Largeur_Bouche (P);
         Exiger (Largeur >= 39 and Largeur <= 152);
         for J in 0 .. Largeur - 1 loop
            Expressions.Bouche (P, J, Largeur, L, U, Joint);
            Exiger (L >= 8 and U <= 214 and L <= U);
            if R = 0 then Exiger (Joint = 1 and U - L <= 84); end if;
            if R = 100 then
               Exiger (Largeur = 39);
               if J = 0 then Exiger (U - L = 140); end if;
               if J = 38 then Exiger (Joint = -1); end if;
            end if;
         end loop;
      end loop;
   end loop;
   --  Valeurs du canevas HTML des deux profils fournis.
   Exiger (W = 192);
   if F = 0 then
      Exiger (Nb = 8687 and Blancs = 4388 and Prunelles = 714);
   elsif Integer (A (1)) = 0 then
      Exiger (Nb = 7548 and Blancs = 3929 and Prunelles = 701);
   else
      Exiger (Nb = 7548 and Blancs = 3499 and Prunelles = 714);
   end if;
end Essai;
