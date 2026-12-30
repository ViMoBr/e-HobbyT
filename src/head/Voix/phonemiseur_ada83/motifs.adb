--  SPDX-License-Identifier: GPL-2.0-only
package body Motifs is
   type Genre is (Relais, Car, Tout, Classe, Choix, Ouvre, Ferme, Rappel,
                  Debut_Texte, Fin_Texte, Regard, Accepte);
   type Noeud is record
      G        : Genre := Relais;
      A, B     : Natural := 0;     --  suite, puis autre branche ou sous-motif
      N        : Natural := 0;     --  lettre, classe ou groupe
      Arriere, Negatif : Boolean := False;
   end record;
   Max_Noeuds : constant := 30_000;
   Noeuds : array (1 .. Max_Noeuds) of Noeud;
   Nb : Natural := 0;

   type Ensemble is array (Lettre) of Boolean;
   pragma Pack (Ensemble);
   Max_Classes : constant := 200;
   Classes : array (1 .. Max_Classes) of Ensemble;
   Nb_Classes : Natural := 0;

   type Bornes is array (Numero_Groupe) of Natural;
   Debuts, Fins : Bornes := (others => 0);

   function Noeuds_Utilises return Natural is
   begin
      return Nb;
   end Noeuds_Utilises;

   procedure Nouveau (V : Noeud; I : out Natural) is
   begin
      if Nb = Max_Noeuds then raise Tables_Pleines; end if;
      Nb := Nb + 1;
      Noeuds (Nb) := V;
      I := Nb;
   end Nouveau;

   procedure Ranger_Classe (E : Ensemble; I : out Natural) is
   begin
      for J in 1 .. Nb_Classes loop
         if Classes (J) = E then I := J; return; end if;
      end loop;
      if Nb_Classes = Max_Classes then raise Tables_Pleines; end if;
      Nb_Classes := Nb_Classes + 1;
      Classes (Nb_Classes) := E;
      I := Nb_Classes;
   end Ranger_Classe;

   procedure Compiler (Source : Suite; M : out Motif) is
      P : Positive := Source'First;     --  prochaine lettre a lire
      Groupes : Natural := 0;
      Deb, Fin, Dernier : Natural;

      function Voici (C : Character) return Boolean is
      begin
         return P <= Source'Last and then Source (P) = L (C);
      end Voici;

      function Voici (S : String) return Boolean is
      begin
         if S'Length > Source'Last - P + 1 then return False; end if;
         for J in S'Range loop
            if Source (P + J - S'First) /= L (S (J)) then return False; end if;
         end loop;
         return True;
      end Voici;

      procedure Exiger (C : Character) is
      begin
         if not Voici (C) then raise Motif_Invalide; end if;
         P := P + 1;
      end Exiger;

      procedure Predefinie (C : Lettre; E : in out Ensemble; Connue : out Boolean) is
      begin
         Connue := True;
         if C = L ('d') then
            for I in Lettre range 48 .. 57 loop E (I) := True; end loop;
         elsif C = L ('D') then
            for I in Lettre loop
               if I not in 48 .. 57 then E (I) := True; end if;
            end loop;
         elsif C = L ('s') then
            for I in Lettre loop
               if Est_Blanc (I) then E (I) := True; end if;
            end loop;
         else
            Connue := False;
         end if;
      end Predefinie;

      procedure Lire_Classe (I : out Natural) is
         E : Ensemble := (others => False);
         Inverse, Connue : Boolean := False;
         C, D : Lettre;
      begin
         if Voici ('^') then Inverse := True; P := P + 1; end if;
         loop
            if P > Source'Last then raise Motif_Invalide; end if;
            C := Source (P);
            exit when C = L (']');
            P := P + 1;
            Connue := False;
            if C = L ('\') then
               if P > Source'Last then raise Motif_Invalide; end if;
               C := Source (P);
               P := P + 1;
               Predefinie (C, E, Connue);
            elsif C = L ('_') then
               C := Espace;
            end if;
            if not Connue then
               D := C;
               if Voici ('-') and then P < Source'Last
                 and then Source (P + 1) /= L (']')
               then
                  D := Source (P + 1);
                  P := P + 2;
               end if;
               for K in C .. D loop E (K) := True; end loop;
            end if;
         end loop;
         P := P + 1;
         if Inverse then
            for K in Lettre loop E (K) := not E (K); end loop;
         end if;
         Ranger_Classe (E, I);
      end Lire_Classe;

      --  Chaque fragment va de D a F ; F est un relais dont A reste a lier.
      procedure Lire_Choix (D, F : out Natural);

      procedure Lire_Atome (D, F : out Natural) is
         V : Noeud;
         X, Y, S, Fs : Natural;
         C : Lettre;
         E : Ensemble := (others => False);
         Connue : Boolean;
      begin
         Nouveau (V, X);
         F := X;
         V.A := X;
         C := Source (P);
         P := P + 1;
         if C = L ('(') then
            if Voici ("?:") then
               P := P + 2;
               Lire_Choix (S, Fs);
               Exiger (')');
               Noeuds (Fs).A := X;
               D := S;
               return;
            elsif Voici ('?') then
               V.G := Regard;
               P := P + 1;
               if Voici ('<') then V.Arriere := True; P := P + 1; end if;
               if Voici ('!') then V.Negatif := True;
               elsif not Voici ('=') then raise Motif_Invalide; end if;
               P := P + 1;
               Lire_Choix (S, Fs);
               Exiger (')');
               Nouveau ((Accepte, 0, 0, 0, V.Arriere, False), Y);
               Noeuds (Fs).A := Y;
               V.B := S;
            else
               if Groupes = Max_Groupes then raise Motif_Invalide; end if;
               Groupes := Groupes + 1;
               V.G := Ferme;
               V.N := Groupes;
               Lire_Choix (S, Fs);
               Exiger (')');
               Nouveau (V, Y);
               Noeuds (Fs).A := Y;
               V.G := Ouvre;
               V.A := S;
            end if;
         elsif C = L ('[') then
            V.G := Classe; Lire_Classe (V.N);
         elsif C = L ('.') then V.G := Tout;
         elsif C = L ('^') then V.G := Debut_Texte;
         elsif C = L ('$') then V.G := Fin_Texte;
         elsif C = L ('_') then V.G := Car; V.N := Natural (Espace);
         elsif C = L ('\') then
            if P > Source'Last then raise Motif_Invalide; end if;
            C := Source (P);
            P := P + 1;
            Predefinie (C, E, Connue);
            if Connue then V.G := Classe; Ranger_Classe (E, V.N);
            elsif C in 49 .. 57 then V.G := Rappel; V.N := Natural (C) - 48;
            else V.G := Car; V.N := Natural (C); end if;
         else
            V.G := Car; V.N := Natural (C);
         end if;
         Nouveau (V, Y);
         D := Y;
      end Lire_Atome;

      procedure Lire_Nombre (N : out Natural; Present : out Boolean) is
         V : Natural := 0;
         Vu : Boolean := False;
      begin
         while P <= Source'Last and then Source (P) in 48 .. 57 loop
            V := V * 10 + Natural (Source (P)) - 48;
            Vu := True;
            P := P + 1;
         end loop;
         N := V;
         Present := Vu;
      end Lire_Nombre;

      procedure Lire_Repetition (D, F : out Natural) is
         Source_Atome : constant Positive := P;
         Groupes_Avant : constant Natural := Groupes;
         Apres : Positive;
         D1, F1, X, Queue, Mini, Maxi : Natural;
         Infini, Present : Boolean := False;

         --  Relit l'atome pour en fabriquer un nouvel exemplaire.
         procedure Exemplaire is
         begin
            P := Source_Atome;
            Groupes := Groupes_Avant;
            Lire_Atome (D1, F1);
         end Exemplaire;
      begin
         Lire_Atome (D1, F1);
         Mini := 1; Maxi := 1;
         if    Voici ('?') then Mini := 0; P := P + 1;
         elsif Voici ('*') then Mini := 0; Infini := True; P := P + 1;
         elsif Voici ('+') then Infini := True; P := P + 1;
         elsif Voici ('{') then
            P := P + 1;
            Lire_Nombre (Mini, Present);
            if not Present then raise Motif_Invalide; end if;
            Maxi := Mini;
            if Voici (',') then
               P := P + 1;
               Lire_Nombre (Maxi, Present);
               Infini := not Present;
            end if;
            Exiger ('}');
         else
            D := D1; F := F1;
            return;
         end if;
         Apres := P;
         Nouveau ((Relais, 0, 0, 0, False, False), X);
         D := X;
         Queue := X;
         for I in 1 .. Mini loop
            Exemplaire;
            Noeuds (Queue).A := D1;
            Queue := F1;
         end loop;
         if Infini then
            Exemplaire;
            Nouveau ((Relais, 0, 0, 0, False, False), X);
            Nouveau ((Choix, D1, X, 0, False, False), Mini);
            Noeuds (Queue).A := Mini;
            Noeuds (F1).A := Mini;
            Queue := X;
         else
            Nouveau ((Relais, 0, 0, 0, False, False), X);
            for I in Mini + 1 .. Maxi loop
               Exemplaire;
               declare
                  C : Natural;
               begin
                  Nouveau ((Choix, D1, X, 0, False, False), C);
                  Noeuds (Queue).A := C;
               end;
               Queue := F1;
            end loop;
            Noeuds (Queue).A := X;
            Queue := X;
         end if;
         F := Queue;
         P := Apres;
      end Lire_Repetition;

      procedure Lire_Sequence (D, F : out Natural) is
         X, Queue, D1, F1 : Natural;
      begin
         Nouveau ((Relais, 0, 0, 0, False, False), X);
         D := X;
         Queue := X;
         while P <= Source'Last and then not Voici ('|') and then not Voici (')') loop
            Lire_Repetition (D1, F1);
            Noeuds (Queue).A := D1;
            Queue := F1;
         end loop;
         F := Queue;
      end Lire_Sequence;

      procedure Lire_Choix (D, F : out Natural) is
         D1, F1, D2, F2, X, C : Natural;
      begin
         Lire_Sequence (D1, F1);
         if Voici ('|') then
            P := P + 1;
            Lire_Choix (D2, F2);
            Nouveau ((Relais, 0, 0, 0, False, False), X);
            Noeuds (F1).A := X;
            Noeuds (F2).A := X;
            Nouveau ((Choix, D1, D2, 0, False, False), C);
            D := C;
            F := X;
         else
            D := D1;
            F := F1;
         end if;
      end Lire_Choix;
   begin
      if Source'Length = 0 then M := Vide; return; end if;
      Lire_Choix (Deb, Fin);
      if P <= Source'Last then raise Motif_Invalide; end if;
      Nouveau ((Accepte, 0, 0, 0, False, False), Dernier);
      Noeuds (Fin).A := Dernier;
      M := Motif (Deb);
   end Compiler;

   function Reconnait (M : Motif; T : Suite; Depart : Positive) return Boolean is
      Cible : Natural := 0;    --  fin imposee dans un regard en arriere

      function Essai (Premier : Natural; Place : Positive) return Boolean is
         I : Natural := Premier;
         P : Positive := Place;
         Ancien, Long : Natural;
         Ok : Boolean;
      begin
         loop
            declare
               N : Noeud renames Noeuds (I);
            begin
               case N.G is
                  when Relais => null;
                  when Car =>
                     if P > T'Last or else Natural (T (P)) /= N.N then return False; end if;
                     P := P + 1;
                  when Tout =>
                     if P > T'Last then return False; end if;
                     P := P + 1;
                  when Classe =>
                     if P > T'Last or else not Classes (N.N) (T (P)) then return False; end if;
                     P := P + 1;
                  when Choix =>
                     if Essai (N.A, P) then return True; end if;
                  when Ouvre =>
                     Ancien := Debuts (N.N);
                     Debuts (N.N) := P;
                     if Essai (N.A, P) then return True; end if;
                     Debuts (N.N) := Ancien;
                     return False;
                  when Ferme =>
                     Ancien := Fins (N.N);
                     Fins (N.N) := P - 1;
                     if Essai (N.A, P) then return True; end if;
                     Fins (N.N) := Ancien;
                     return False;
                  when Rappel =>
                     Long := Fins (N.N) + 1 - Debuts (N.N);
                     if Long > T'Last + 1 - P or else
                       T (P .. P + Long - 1) /= T (Debuts (N.N) .. Fins (N.N))
                     then
                        return False;
                     end if;
                     P := P + Long;
                  when Debut_Texte =>
                     if P /= T'First then return False; end if;
                  when Fin_Texte =>
                     if P <= T'Last then return False; end if;
                  when Regard =>
                     Ok := False;
                     if N.Arriere then
                        Ancien := Cible;
                        Cible := P;
                        for K in reverse T'First .. P loop
                           Ok := Essai (N.B, K);
                           exit when Ok;
                        end loop;
                        Cible := Ancien;
                     else
                        Ok := Essai (N.B, P);
                     end if;
                     if Ok = N.Negatif then return False; end if;
                  when Accepte =>
                     if N.Arriere then return P = Cible; end if;
                     Trouve_Fin := P;
                     return True;
               end case;
               if N.G = Choix then I := N.B; else I := N.A; end if;
            end;
         end loop;
      end Essai;
   begin
      if M = Vide then Trouve_Fin := Depart; return True; end if;
      return Essai (Natural (M), Depart);
   end Reconnait;

   procedure Chercher (M : Motif; T : Suite;
                       Trouve : out Boolean; Debut, Apres : out Positive) is
   begin
      Trouve := False;
      Debut := T'First;
      Apres := T'First;
      for I in T'First .. T'Last + 1 loop
         if Reconnait (M, T, I) then
            Trouve := True;
            Debut := I;
            Apres := Trouve_Fin;
            return;
         end if;
      end loop;
   end Chercher;

   procedure Groupe (N : Numero_Groupe; Debut : out Positive; Fin : out Natural) is
   begin
      Debut := Debuts (N);
      Fin := Fins (N);
   end Groupe;
end Motifs;
