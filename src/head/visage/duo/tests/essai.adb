with Profil, Controle, Oeil;
procedure Essai is
   use Oeil;
   A : Profil.Tableau := Profil.Donnees;
   W : constant Integer := Integer (A (3));
   F : constant Integer := Integer (A (11));
   S, Ref : Segment;
   C : Teinte;
   type Colonne is array (0 .. 143) of Teinte;
   Ecran : Colonne;
   Nb, Blancs, Prunelles, Avant, K : Integer;
   procedure Exiger (OK : Boolean) is
   begin
      if not OK then raise Program_Error; end if;
   end Exiger;
begin
   Exiger (Controle.Valide (A));
   A (3) := 255;
   Exiger (not Controle.Valide (A));
   Configurer;
   Nb := 0; Blancs := 0; Prunelles := 0;
   for J in 0 .. W - 1 loop
      --  Pose initiale, y compris si la fermeture precedente vaut deja F.
      Calculer (J, F, F, True, S);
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
      Avant := F;
      for I in 0 .. 200 loop
         K := 100 - abs (100 - I);
         Calculer (J, K, Avant, False, S);
         Calculer (J, K, 0, True, Ref);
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
         Avant := K;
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
