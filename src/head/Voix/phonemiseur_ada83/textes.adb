--  SPDX-License-Identifier: GPL-2.0-only
package body Textes is

   function L (C : Character) return Lettre is
   begin
      return Lettre (Character'Pos (C));
   end L;

   function Est_Blanc (C : Lettre) return Boolean is
   begin
      return C = 32 or C in 9 .. 13 or C = 160;
   end Est_Blanc;

   function Minuscule (C : Lettre) return Lettre is
   begin
      if C in 65 .. 90 or (C in 192 .. 222 and C /= 215) then
         return C + 32;
      end if;
      return C;
   end Minuscule;

   procedure Vider (T : in out Texte) is
   begin
      T.Long := 0;
   end Vider;

   procedure Ajouter (T : in out Texte; C : Lettre) is
   begin
      if T.Long = Max_Texte then raise Texte_Trop_Long; end if;
      T.Long := T.Long + 1;
      T.Car (T.Long) := C;
   end Ajouter;

   procedure Ajouter (T : in out Texte; S : Suite) is
   begin
      if S'Length > Max_Texte - T.Long then raise Texte_Trop_Long; end if;
      T.Car (T.Long + 1 .. T.Long + S'Length) := S;
      T.Long := T.Long + S'Length;
   end Ajouter;

   procedure Decoder (S : String; T : in out Texte; Typographie : Boolean) is
      I : Natural := S'First;
      N, Code, Octet : Natural;
      Valide : Boolean;

      procedure Mettre (M : String) is
      begin
         for J in M'Range loop Ajouter (T, L (M (J))); end loop;
      end Mettre;

      procedure Ranger (V : Natural) is
      begin
         if not Typographie then
            if V < 256 then Ajouter (T, Lettre (V)); else Mettre (" "); end if;
            return;
         end if;
         case V is
            when 16#A0# | 16#AB# | 16#BB# | 16#AD# => Mettre (" ");
            when 16#C1# | 16#C3# | 16#C5# | 16#E1# | 16#E3# | 16#E5# => Mettre ("a");
            when 16#C6# | 16#E6# => Mettre ("ae");
            when 16#CC# | 16#CD# | 16#EC# | 16#ED# => Mettre ("i");
            when 16#D2# | 16#D3# | 16#D5# | 16#D8#
               | 16#F2# | 16#F3# | 16#F5# | 16#F8# => Mettre ("o");
            when 16#DA# | 16#FA# => Mettre ("u");
            when 16#DD# | 16#FD# | 16#FF# | 16#178# => Mettre ("y");
            when 16#DF# => Mettre ("ss");
            when 16#152# | 16#153# => Mettre ("oe");
            when 16#2018# | 16#2019# | 16#2BC# => Mettre ("'");
            when 16#2010# .. 16#2013# => Mettre ("-");
            when 16#2014# => Mettre (", ");
            when 16#2026# => Mettre (".");
            when 16#20AC# => Mettre (" euros ");
            when others =>
               if V < 256 then Ajouter (T, Lettre (V)); else Mettre (" "); end if;
         end case;
      end Ranger;
   begin
      while I <= S'Last loop
         Octet := Character'Pos (S (I));
         if    Octet in 16#C2# .. 16#DF# then N := 1; Code := Octet - 16#C0#;
         elsif Octet in 16#E0# .. 16#EF# then N := 2; Code := Octet - 16#E0#;
         elsif Octet in 16#F0# .. 16#F4# then N := 3; Code := Octet - 16#F0#;
         else  N := 0; Code := Octet; end if;
         Valide := N <= S'Last - I;
         if Valide then
            for J in 1 .. N loop
               Octet := Character'Pos (S (I + J));
               if Octet not in 16#80# .. 16#BF# then Valide := False; exit; end if;
               Code := Code * 64 + Octet - 16#80#;
            end loop;
         end if;
         if Valide then
            Ranger (Code);
            I := I + N + 1;
         else
            Ranger (Character'Pos (S (I)));
            I := I + 1;
         end if;
      end loop;
   end Decoder;
end Textes;
