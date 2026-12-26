--  Sur le PC avec les controles de bornes actifs. Sortie PPM du regard.
with Oeil; use Oeil;
with Text_IO; use Text_IO;
procedure Test_Oeil is
   type Image is array (Rangee) of Ligne;
   A, B : Image;
   P : Pose := (0, 0, 0, 0, 0);
   Nombre, Precedent : Integer;

   procedure Verifier (OK : Boolean) is
   begin
      if not OK then
         raise Program_Error;
      end if;
   end Verifier;

   procedure Calculer (Face : Cote; Vue : out Image) is
   begin
      Preparer (Face, P);
      for Y in Rangee loop
         Dessiner (Y, Vue (Y));
      end loop;
   end Calculer;

   function Zone (T : Teinte) return Integer is
   begin
      if T = Peau then
         return 0;
      elsif T = Trait then
         return 1;
      else
         return 2;
      end if;
   end Zone;

   procedure Sauver is
      F : File_Type;
      type Couleurs is array (Teinte) of String (1 .. 12);
      RGB : constant Couleurs :=
        ("247 215 197 ", " 99  97  99 ", "255 255 255 ", " 58  73  82 ",
         "123 166 197 ", "  8   8   8 ", "206 223 239 ");
   begin
      Create (F, Out_File, "oeil.ppm");
      Put_Line (F, "P3");
      Put_Line (F, "80 64");
      Put_Line (F, "255");
      for Y in Rangee loop
         for X in Colonne loop
            Put (F, RGB (A (Y) (X)));
            if X mod 5 = 4 then
               New_Line (F);
            end if;
         end loop;
      end loop;
      Close (F);
   end Sauver;
begin
   Calculer (Gauche, A);
   Verifier (A (35) (39) = Pupille and A (29) (33) = Reflet);
   Sauver;
   for Angle in -15 .. 15 loop
      P.Inclinaison := Angle;
      Precedent := 80 * 64;
      for K in 0 .. 100 loop
         P.Fermeture := K;
         Calculer (Gauche, A);
         Calculer (Droite, B);
         Nombre := 0;
         for Y in Rangee loop
            for X in Colonne loop
               Verifier (Zone (A (Y) (X)) = Zone (B (Y) (79 - X)));
               if Y = 0 or Y = 63 or X = 0 or X = 79 then
                  Verifier (A (Y) (X) = Peau);
               end if;
               if Zone (A (Y) (X)) = 2 then
                  Nombre := Nombre + 1;
               end if;
            end loop;
         end loop;
         Verifier (Nombre <= Precedent);
         if K = 0 then
            Verifier (Nombre > 0);
         elsif K = 100 then
            Verifier (Nombre = 0);
         end if;
         Precedent := Nombre;
      end loop;
   end loop;
   for Sens in Cote loop
      for S in -1 .. 1 loop
         P := (0, 0, S * 14, S * 10, S * 8);
         Calculer (Sens, A);
         P.Fermeture := 100;
         Calculer (Sens, B);
         for Y in Rangee loop
            for X in Colonne loop
               Verifier (Zone (B (Y) (X)) /= 2);
            end loop;
         end loop;
      end loop;
   end loop;
   Put_Line ("OK - 31 inclinaisons, 101 fermetures, 2 cotes et regards extremes");
end Test_Oeil;
