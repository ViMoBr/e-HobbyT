--  SPDX-License-Identifier: GPL-2.0-only
--  Adapte de ttp.py de Cicero TTS 0.7.2 (N. Pitre, S. Doyon), GPL v2.
with Text_IO;
with Motifs; use Motifs;
package body Phonemiseur is

   ---------------------------------------------------------------------
   --  Tables
   ---------------------------------------------------------------------
   Reserve : Suite (1 .. 20_000);        --  lettres des cibles et remplacements
   Fin_Reserve : Natural := 0;
   type Extrait is record
      Debut : Positive := 1;
      Fin   : Natural := 0;
   end record;

   Max_Regles : constant := 1000;
   type Regle is record
      Gauche, Droite : Motif;
      Cible : Extrait;
      Debut_Sons : Positive := 1;
      Fin_Sons   : Natural := 0;
      Suivante   : Natural := 0;         --  meme premiere lettre
   end record;
   Regles : array (1 .. Max_Regles) of Regle;
   Nb_Regles : Natural := 0;
   Tete, Queue : array (Lettre) of Natural := (others => 0);
   Sons_Regles : Suite_Phonemes (1 .. 3000);
   Nb_Sons_Regles : Natural := 0;

   Max_Filtres : constant := 300;
   type Filtre is record
      Cherche : Motif;
      Remplace : Extrait;
   end record;
   Filtres : array (1 .. Max_Filtres) of Filtre;
   Nb_Filtres : Natural := 0;

   Classes : array (Lettre) of Extrait;
   Est_Classe : array (Lettre) of Boolean := (others => False);

   type Fiche is record
      Nom   : String (1 .. 2) := "  ";
      Long  : Natural := 1;
      G     : Nature := Consonne;
      Duree : Natural := 0;
      --  Pour une pause, prosodie du mot qui la precede et du suivant.
      Avant, Apres : Integer := 0;
      Nb_Courbes   : Natural := 0;
   end record;
   Fiches : array (Phoneme) of Fiche;
   Nb_Fiches : Natural := 0;
   Max_Syllabes : constant := 6;
   type Courbe is record
      Nb : Natural := 0;
      Pt : Suite_Points;
   end record;
   Courbes : array (Phoneme, 1 .. Max_Syllabes, 1 .. Max_Syllabes) of Courbe;

   Ignorees : Natural := 0;

   ---------------------------------------------------------------------
   --  Acces
   ---------------------------------------------------------------------
   function Nom (P : Phoneme) return String is
   begin
      return Fiches (P).Nom (1 .. Fiches (P).Long);
   end Nom;

   function Genre (P : Phoneme) return Nature is
   begin
      return Fiches (P).G;
   end Genre;

   function Lettres_Ignorees return Natural is
   begin
      return Ignorees;
   end Lettres_Ignorees;

   procedure Compter (Regles, Filtres, Symboles : out Natural) is
   begin
      Regles := Nb_Regles;
      Filtres := Nb_Filtres;
      Symboles := Nb_Fiches;
   end Compter;

   ---------------------------------------------------------------------
   --  Chargement
   ---------------------------------------------------------------------
   function Egal (S : Suite; M : String) return Boolean is
   begin
      if S'Length /= M'Length then return False; end if;
      for I in M'Range loop
         if S (S'First + I - M'First) /= L (M (I)) then return False; end if;
      end loop;
      return True;
   end Egal;

   function Chercher_Phoneme (S : Suite) return Phoneme is
   begin
      for I in 1 .. Nb_Fiches loop
         if Egal (S, Nom (Phoneme (I))) then return Phoneme (I); end if;
      end loop;
      raise Regle_Invalide;
   end Chercher_Phoneme;

   procedure Garder (S : Suite; E : out Extrait) is
   begin
      if S'Length > Reserve'Last - Fin_Reserve then raise Regle_Invalide; end if;
      Reserve (Fin_Reserve + 1 .. Fin_Reserve + S'Length) := S;
      E := (Fin_Reserve + 1, Fin_Reserve + S'Length);
      Fin_Reserve := Fin_Reserve + S'Length;
   end Garder;

   function Entier (S : Suite) return Integer is
      V : Integer := 0;
      D : Positive := S'First;
   begin
      if S'Length = 0 then raise Regle_Invalide; end if;
      if S (D) = L ('-') then D := D + 1; end if;
      if D > S'Last then raise Regle_Invalide; end if;
      for I in D .. S'Last loop
         if S (I) not in 48 .. 57 then raise Regle_Invalide; end if;
         V := V * 10 + Integer (S (I)) - 48;
      end loop;
      if D > S'First then return -V; end if;
      return V;
   end Entier;

   procedure Traiter_Ligne (Ligne : Suite) is
      Max_Mots : constant := 40;
      Mots : array (1 .. Max_Mots) of Extrait;
      Nb : Natural := 0;
      I : Positive := Ligne'First;

      function Mot (N : Positive) return Suite is
      begin
         if N > Nb then raise Regle_Invalide; end if;
         return Ligne (Mots (N).Debut .. Mots (N).Fin);
      end Mot;

      --  Remplace les classes (une majuscule) par leur definition.
      procedure Developper (S : Suite; T : in out Texte) is
      begin
         for J in S'Range loop
            if Est_Classe (S (J)) then
               Developper (Reserve (Classes (S (J)).Debut .. Classes (S (J)).Fin), T);
            else
               Ajouter (T, S (J));
            end if;
         end loop;
      end Developper;

      procedure Contexte (S : Suite; A_Gauche : Boolean; M : out Motif) is
         T : Texte;
      begin
         Developper (S, T);
         if A_Gauche then Ajouter (T, L ('$')); end if;
         Compiler (T.Car (1 .. T.Long), M);
      end Contexte;

      procedure Lire_Regle is
         R : Regle;
         Rang : Positive := 1;           --  du mot [[
         Tampon : Extrait;
         Premiere : Lettre;
      begin
         R.Gauche := Motifs.Vide;
         R.Droite := Motifs.Vide;
         if not Egal (Mot (1), "[[") then
            Contexte (Mot (1), True, R.Gauche);
            Rang := 2;
         end if;
         Garder (Mot (Rang + 1), Tampon);
         for J in Tampon.Debut .. Tampon.Fin loop
            if Reserve (J) = L ('_') then Reserve (J) := Espace; end if;
         end loop;
         R.Cible := Tampon;
         if not Egal (Mot (Rang + 2), "]]") then raise Regle_Invalide; end if;
         Rang := Rang + 3;
         if not Egal (Mot (Rang), "->") then
            Contexte (Mot (Rang), False, R.Droite);
            Rang := Rang + 1;
            if not Egal (Mot (Rang), "->") then raise Regle_Invalide; end if;
         end if;
         R.Debut_Sons := Nb_Sons_Regles + 1;
         for J in Rang + 1 .. Nb loop
            Nb_Sons_Regles := Nb_Sons_Regles + 1;
            Sons_Regles (Nb_Sons_Regles) := Chercher_Phoneme (Mot (J));
         end loop;
         R.Fin_Sons := Nb_Sons_Regles;
         Nb_Regles := Nb_Regles + 1;
         Regles (Nb_Regles) := R;
         Premiere := Reserve (Tampon.Debut);
         if Tete (Premiere) = 0 then Tete (Premiere) := Nb_Regles;
         else Regles (Queue (Premiere)).Suivante := Nb_Regles; end if;
         Queue (Premiere) := Nb_Regles;
      end Lire_Regle;

      procedure Lire_Filtre is
         T : Texte;
         D, F : Natural := 0;
         R : Filtre;
      begin
         if not Egal (Mot (2), "->") then raise Regle_Invalide; end if;
         for J in Mots (2).Fin + 1 .. Ligne'Last loop
            if Ligne (J) = L ('"') then
               if D = 0 then D := J; end if;
               F := J;
            end if;
         end loop;
         if F <= D then raise Regle_Invalide; end if;
         Developper (Mot (1), T);
         Compiler (T.Car (1 .. T.Long), R.Cherche);
         Garder (Ligne (D + 1 .. F - 1), R.Remplace);
         Nb_Filtres := Nb_Filtres + 1;
         Filtres (Nb_Filtres) := R;
      end Lire_Filtre;

      procedure Lire_Phoneme is
         F : Fiche;
         M : constant Suite := Mot (2);
      begin
         if M'Length > 2 then raise Regle_Invalide; end if;
         F.Long := M'Length;
         for J in 1 .. M'Length loop
            F.Nom (J) := Character'Val (M (M'First + J - 1));
         end loop;
         if    Egal (Mot (3), "V") then F.G := Voyelle;
         elsif Egal (Mot (3), "P") then F.G := Pause;
         elsif not Egal (Mot (3), "C") then raise Regle_Invalide; end if;
         F.Duree := Entier (Mot (4));
         Nb_Fiches := Nb_Fiches + 1;
         Fiches (Phoneme (Nb_Fiches)) := F;
      end Lire_Phoneme;

      procedure Lire_Vitesse is
         P : constant Phoneme := Chercher_Phoneme (Mot (2));
         M : constant Suite := Mot (3);
      begin
         if M (M'Last) /= L (',') then raise Regle_Invalide; end if;
         Fiches (P).Avant := Entier (M (M'First .. M'Last - 1));
         Fiches (P).Apres := Entier (Mot (4));
      end Lire_Vitesse;

      procedure Lire_Melodie is
         P : constant Phoneme := Chercher_Phoneme (Mot (2));
         M : constant Suite := Mot (3);          --  [n]
         N : Natural;
         Voyelle_No, Valeur, Rang : Natural := 0;
         Dans, En_Nombre : Boolean := False;
         C : Lettre;
         procedure Finir_Nombre is
         begin
            if not En_Nombre then return; end if;
            En_Nombre := False;
            Rang := Rang + 1;
            declare
               V : Courbe renames Courbes (P, N, Voyelle_No);
            begin
               if Rang mod 2 = 1 then
                  V.Pt (Rang / 2 + 1).Position := Valeur;
               else
                  V.Pt (Rang / 2).Hauteur := Valeur;
                  V.Nb := Rang / 2;
               end if;
            end;
            Valeur := 0;
         end Finir_Nombre;
      begin
         N := Entier (M (M'First + 1 .. M'Last - 1));
         if N /= Fiches (P).Nb_Courbes + 1 then raise Regle_Invalide; end if;
         for J in Mots (3).Fin + 1 .. Ligne'Last loop
            C := Ligne (J);
            if C = L ('"') then
               Finir_Nombre;
               Dans := not Dans;
               if Dans then Voyelle_No := Voyelle_No + 1; Rang := 0; end if;
            elsif Dans and C in 48 .. 57 then
               Valeur := Valeur * 10 + Natural (C) - 48;
               En_Nombre := True;
            else
               Finir_Nombre;
            end if;
         end loop;
         if Voyelle_No /= N then raise Regle_Invalide; end if;
         Fiches (P).Nb_Courbes := N;
      end Lire_Melodie;
   begin
      while I <= Ligne'Last loop
         if Est_Blanc (Ligne (I)) then
            I := I + 1;
         else
            if Nb = Max_Mots then raise Regle_Invalide; end if;
            Nb := Nb + 1;
            Mots (Nb).Debut := I;
            while I <= Ligne'Last and then not Est_Blanc (Ligne (I)) loop
               I := I + 1;
            end loop;
            Mots (Nb).Fin := I - 1;
         end if;
      end loop;
      if Nb = 0 then return; end if;
      if Egal (Mot (1), "CLASS") then
         declare
            M : constant Suite := Mot (2);
         begin
            Garder (Mot (3), Classes (M (M'First)));
            Est_Classe (M (M'First)) := True;
         end;
      elsif Egal (Mot (1), "PHO") then Lire_Phoneme;
      elsif Egal (Mot (1), "PROSO_SPEED") then Lire_Vitesse;
      elsif Egal (Mot (1), "PROSO_PITCH") then Lire_Melodie;
      elsif Egal (Mot (1), "[[") or else Egal (Mot (2), "[[") then Lire_Regle;
      else Lire_Filtre;
      end if;
   end Traiter_Ligne;

   procedure Charger (Nom_Fichier : String) is
      F : Text_IO.File_Type;
      Tampon : String (1 .. 1000);
      Long, Fin : Natural;
      Ligne : Texte;
   begin
      Ligne_Fautive := 0;
      Text_IO.Open (F, Text_IO.In_File, Nom_Fichier);
      while not Text_IO.End_Of_File (F) loop
         Text_IO.Get_Line (F, Tampon, Long);
         Ligne_Fautive := Ligne_Fautive + 1;
         Vider (Ligne);
         Decoder (Tampon (1 .. Long), Ligne, False);
         --  Un # non precede de \ ouvre un commentaire.
         Fin := Ligne.Long;
         for I in 1 .. Ligne.Long loop
            if Ligne.Car (I) = L ('#')
              and then (I = 1 or else Ligne.Car (I - 1) /= L ('\'))
            then
               Fin := I - 1;
               exit;
            end if;
         end loop;
         begin
            Traiter_Ligne (Ligne.Car (1 .. Fin));
         exception
            when Motif_Invalide | Tables_Pleines | Constraint_Error | Numeric_Error =>
               raise Regle_Invalide;
         end;
      end loop;
      Text_IO.Close (F);
      Ligne_Fautive := 0;
   end Charger;

   ---------------------------------------------------------------------
   --  Phonetisation
   ---------------------------------------------------------------------
   --  Minuscules ; une suite de blancs devient un blanc, ou blanc et TAB.
   procedure Preparer (T : Texte; R : in out Texte) is
      Blancs : Natural := 0;
   begin
      for I in 1 .. T.Long loop
         if Est_Blanc (T.Car (I)) then
            Blancs := Blancs + 1;
            if Blancs = 1 then Ajouter (R, Espace);
            elsif Blancs = 2 then Ajouter (R, Tab); end if;
         else
            Blancs := 0;
            Ajouter (R, Minuscule (T.Car (I)));
         end if;
      end loop;
   end Preparer;

   procedure Appliquer (F : Filtre; T : in out Texte) is
      R : Texte;
      Place : Positive := 1;             --  debut du texte encore a traiter
      Trouve : Boolean;
      D, A, Gd : Positive;
      Gf, N : Natural;
      I : Positive;
   begin
      Chercher (F.Cherche, T.Car (1 .. T.Long), Trouve, D, A);
      if not Trouve then return; end if;
      loop
         Ajouter (R, T.Car (Place .. D - 1));
         I := F.Remplace.Debut;
         while I <= F.Remplace.Fin loop
            if Reserve (I) = L ('\') and I < F.Remplace.Fin then
               I := I + 1;
               N := 0;
               if Reserve (I) = L ('g') then         --  \g<10>
                  I := I + 2;
                  while Reserve (I) /= L ('>') loop
                     N := N * 10 + Natural (Reserve (I)) - 48;
                     I := I + 1;
                  end loop;
               elsif Reserve (I) in 49 .. 57 then
                  N := Natural (Reserve (I)) - 48;
               end if;
               if N = 0 then
                  Ajouter (R, Reserve (I));
               else
                  Groupe (N, Gd, Gf);
                  Ajouter (R, T.Car (Gd .. Gf));
               end if;
            else
               Ajouter (R, Reserve (I));
            end if;
            I := I + 1;
         end loop;
         if A = D then                   --  rien consomme : avancer quand meme
            exit when A > T.Long;
            Ajouter (R, T.Car (A));
            A := A + 1;
         end if;
         --  Comme dans Cicero, la suite est relue comme un nouveau texte.
         Place := A;
         exit when Place > T.Long;
         Chercher (F.Cherche, T.Car (Place .. T.Long), Trouve, D, A);
         exit when not Trouve;
      end loop;
      Ajouter (R, T.Car (Place .. T.Long));
      T := R;
   end Appliquer;

   procedure Phonetiser (T : Texte; R : in out Liste_Phonemes) is
      Memoire : constant := 20;          --  contexte gauche, comme Cicero
      X : Texte;
      P : Positive := 1;
      G, N : Natural;
      Bon, Trouve : Boolean;
      D, A : Positive;
   begin
      R.Long := 0;
      Preparer (T, X);
      for I in 1 .. Nb_Filtres loop
         Appliquer (Filtres (I), X);
      end loop;
      while P <= X.Long loop
         Bon := False;
         N := Tete (X.Car (P));
         if P > Memoire then G := P - Memoire; else G := 1; end if;
         while N /= 0 loop
            declare
               Q : Regle renames Regles (N);
               Long : constant Natural := Q.Cible.Fin - Q.Cible.Debut + 1;
            begin
               if Long <= X.Long - P + 1 and then
                 X.Car (P .. P + Long - 1) = Reserve (Q.Cible.Debut .. Q.Cible.Fin)
                 and then Reconnait (Q.Droite, X.Car (P .. X.Long), P + Long)
               then
                  Trouve := Q.Gauche = Motifs.Vide;
                  if not Trouve then
                     Chercher (Q.Gauche, X.Car (G .. P - 1), Trouve, D, A);
                  end if;
                  if Trouve then
                     for J in Q.Debut_Sons .. Q.Fin_Sons loop
                        if R.Long = Max_Sons then raise Trop_De_Sons; end if;
                        R.Long := R.Long + 1;
                        R.Elt (R.Long) := Sons_Regles (J);
                     end loop;
                     P := P + Long;
                     Bon := True;
                  end if;
               end if;
               exit when Bon;
               N := Q.Suivante;
            end;
         end loop;
         if not Bon then
            Ignorees := Ignorees + 1;
            P := P + 1;
         end if;
      end loop;
   end Phonetiser;

   ---------------------------------------------------------------------
   --  Prosodie
   ---------------------------------------------------------------------
   function Moitie (V : Integer) return Integer is   --  arrondi vers le bas
   begin
      if V < 0 then return (V - 1) / 2; end if;
      return V / 2;
   end Moitie;

   procedure Prosodier (R : Liste_Phonemes; S : in out Liste_Sons) is
      Debut : Positive := 1;
      Fin, Voyelles, Rang, Quelle, Nc : Natural;
      Vitesse : Integer := 0;
      Ponct : Phoneme;
      Durees : array (1 .. Max_Sons) of Natural;

      procedure Etirer (I : Positive) is
      begin
         Durees (I) := Durees (I) * (100 - Vitesse) / 100;
         Vitesse := Moitie (Vitesse);
      end Etirer;
   begin
      S.Long := 0;
      while Debut <= R.Long loop
         --  Un groupe va jusqu'a la pause suivante, comprise.
         Voyelles := 0;
         Fin := Debut;
         loop
            Durees (Fin) := Fiches (R.Elt (Fin)).Duree;
            if Genre (R.Elt (Fin)) = Voyelle then Voyelles := Voyelles + 1; end if;
            exit when Genre (R.Elt (Fin)) = Pause or Fin = R.Long;
            Fin := Fin + 1;
         end loop;
         if Genre (R.Elt (Fin)) = Pause then Ponct := R.Elt (Fin);
         else Ponct := Chercher_Phoneme ((1 => L ('_'))); end if;

         for I in Debut .. Fin loop
            exit when Vitesse = 0;
            Etirer (I);
         end loop;
         Vitesse := Fiches (Ponct).Avant;
         for I in reverse Debut .. Fin loop
            exit when Vitesse = 0;
            Etirer (I);
         end loop;
         Vitesse := Fiches (Ponct).Apres;

         Rang := 0;
         Nc := Fiches (Ponct).Nb_Courbes;
         for I in Debut .. Fin loop
            if Genre (R.Elt (I)) = Voyelle then Rang := Rang + 1; end if;
            if Durees (I) > 0 then
               S.Long := S.Long + 1;
               S.Elt (S.Long).P := R.Elt (I);
               S.Elt (S.Long).Duree := Durees (I);
               S.Elt (S.Long).Nb_Points := 0;
               if Genre (R.Elt (I)) = Voyelle and Nc > 0 then
                  --  Mot plus long que les courbes connues : premiere valeur,
                  --  trou, puis la fin de la derniere courbe.
                  if Voyelles <= Nc then Quelle := Rang;
                  elsif Rang = 1 then Quelle := 1;
                  elsif Rang > Voyelles - Nc + 1 then Quelle := Rang - (Voyelles - Nc);
                  else Quelle := 0; end if;
                  if Quelle > 0 then
                     declare
                        N : Natural := Voyelles;
                     begin
                        if N > Nc then N := Nc; end if;
                        S.Elt (S.Long).Nb_Points := Courbes (Ponct, N, Quelle).Nb;
                        S.Elt (S.Long).Points := Courbes (Ponct, N, Quelle).Pt;
                     end;
                  end if;
               end if;
            end if;
         end loop;
         Debut := Fin + 1;
      end loop;
   end Prosodier;
end Phonemiseur;
