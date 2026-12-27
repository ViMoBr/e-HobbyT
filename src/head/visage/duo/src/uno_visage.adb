--  Arduino UNO R3, ATmega328P 16 MHz, shield ILI9488 parallele 8 bits.
--  Ada 83. Les adresses des registres et leur volatilite dependent de GNAT.
with ATMEGA_328P, ARDUINO_UNO_IOS;

with System;
with Profil, Controle, Expressions;
with Oeil; use Oeil;
procedure UNO_Visage is
   Orientation : constant := 16#48#;  --  MADCTL portrait, BGR

   use Profil;
   type Tic is range 0 .. 65_535;

   --  PC0 a PC5, dans l'ordre des bits du port C de l'AVR.
   type Broche is (RD, WR, RS, CS, RST, A5, PC6, PC7);
   type Signaux is array (Broche) of Boolean;
   pragma Pack (Signaux);
   for Signaux'Size use 8;

   DDR_B, PORT_B, DDR_D, PORT_D : Octet;
   DDR_C, PORT_C : Signaux;
   TCCR1A, TCCR1B, TCNT1L, TCNT1H : Octet;
   for DDR_B  use at 16#24#;
   for PORT_B use at 16#25#;
   for DDR_C  use at 16#27#;
   for PORT_C use at 16#28#;
   for DDR_D  use at 16#2A#;
   for PORT_D use at 16#2B#;
   for TCCR1A use at 16#80#;
   for TCCR1B use at 16#81#;
   for TCNT1L use at 16#84#;
   for TCNT1H use at 16#85#;

   pragma Volatile (DDR_B);
   pragma Volatile (PORT_B);
   pragma Volatile (DDR_D);
   pragma Volatile (PORT_D);
   pragma Volatile (DDR_C);
   pragma Volatile (PORT_C);
   pragma Volatile (TCCR1A);
   pragma Volatile (TCCR1B);
   pragma Volatile (TCNT1L);
   pragma Volatile (TCNT1H);

   --  SD_SS sur D10 reste haut. D11..D13 restent en entree.
   SD_Inactive : constant Octet := 4;
   Sonde : constant Boolean := True;
   Repos : Signaux := (RD .. RST => True, A5..PC7 => False);
   Sans_WR : constant Signaux := (RD=> TRUE, WR => False, RS..PC7 => True);
   Etat : Signaux := Repos;

   type Paire is record
      Fort, Faible : Octet;
   end record;
   Palette : array (Teinte) of Paire;

   --  Bilan du dernier trace complet, conserve pendant le clignement.
   Nb_Colonnes, Nb_Pixels, Nb_Blancs, Nb_Pupille : Integer;
   Courante : Expressions.Pose;
   Autonome : Boolean := True;

   --  USART0 sur D0/D1, 38400 8N1, horloge 16 MHz, U2X = 0.
   Status, Enabled, Format, Div_L, Div_H, Data : Octet;
   for Status use at 16#C0#;
   for Enabled use at 16#C1#;
   for Format use at 16#C2#;
   for Div_L use at 16#C4#;
   for Div_H use at 16#C5#;
   for Data use at 16#C6#;
   pragma Volatile (Status);
   pragma Volatile (Enabled);
   pragma Volatile (Format);
   pragma Volatile (Div_L);
   pragma Volatile (Div_H);
   pragma Volatile (Data);
   Candidat : Profil.Tableau;

   Debut : Tic;
   Quarts : Integer := 0;
   Requete : Octet;

   procedure Donnee (V : Octet);
   pragma Inline (Donnee);

   --  Timer 1 libre, 16 us par pas. Lire le poids faible en premier.
   function Heure return Tic is
      L : constant Octet := TCNT1L;
      H : constant Octet := TCNT1H;
   begin
      return Tic (H) * 256 + Tic (L);
   end Heure;

   --  Un seul tour au maximum entre deux lectures (1,048576 s).
   function Ecoule (Debut : Tic) return Tic is
      Fin : constant Tic := Heure;
   begin
      if Fin >= Debut then
         return Fin - Debut;
      end if;
      return (Tic'Last - Debut) + Fin + 1;
   end Ecoule;

   procedure Attendre (Ms : Positive) is
      Debut : constant Tic := Heure;
      Duree : constant Tic := Tic (Ms) * 62 + Tic (Ms / 2);
   begin
      while Ecoule (Debut) < Duree loop
         null;
      end loop;
   end Attendre;

   --  Les deux bits faibles vont sur PB0 et PB1. On conserve PD0 et PD1.
   --  Ecrire le port C en entier pour chaque front de WR, sans relire le port.
   procedure Donnee (V : Octet) is
      Bas : constant Octet := V mod 4;
   begin
      PORT_D := (V - Bas) + (PORT_D mod 4);
      PORT_B := SD_Inactive + Bas;
      PORT_C := Etat and Sans_WR;
      PORT_C := Etat;
   end Donnee;

   procedure Commande (V : Octet) is
   begin
      Etat (CS) := False;
      Etat (RS) := False;
      PORT_C := Etat;
      Donnee (V);
      Etat (RS) := True;
      PORT_C := Etat;
   end Commande;

   procedure Coord (N : Integer) is
   begin
      Donnee (Octet (N / 256));
      Donnee (Octet (N mod 256));
   end Coord;

   procedure Fenetre (X, Y, Largeur, Hauteur : Integer) is
   begin
      Commande (16#2A#); Coord (X); Coord (X + Largeur - 1);
      Commande (16#2B#); Coord (Y); Coord (Y + Hauteur - 1);
      Commande (16#2C#);
   end Fenetre;

   procedure Initialiser is
   begin
      TCCR1A := 0;
      TCCR1B := 4;
      PORT_C := Repos;

      DDR_C := (RD .. RST => True, A5 => Sonde, PC6..PC7 => False);
      PORT_B := SD_Inactive;
      DDR_B := 16#07#;
      DDR_D := 16#FC# + (DDR_D mod 4);
      Attendre (10);
      PORT_C := (RD .. CS => True, RST..PC7 => False);
      Attendre (20);
      PORT_C := Repos;
      Attendre (150);
      Commande (16#01#); Attendre (150);
      Commande (16#11#); Attendre (150);
      Commande (16#3A#); Donnee (16#55#);  -- RGB565 sur bus 8080
      Commande (16#36#); Donnee (Orientation);
      Commande (16#B6#); Donnee (2); Donnee (2); Donnee (16#3B#);
      Commande (16#13#);
      Commande (16#21#);  -- inversion validee sur la dalle
      Etat := Repos;
      PORT_C := Etat;
   end Initialiser;

   procedure Fond is
   begin
      Fenetre (0, 0, 320, 480);
      for Y in 1 .. 480 loop
         for X in 1 .. 320 loop
            Donnee (Palette (Peau).Fort);
            Donnee (Palette (Peau).Faible);
         end loop;
      end loop;
      Commande (16#29#);
      Etat := Repos;
      PORT_C := Etat;
   end Fond;

   function V (K : Integer) return Integer is
   begin
      return Integer (Profil.Donnees (K));
   end V;

   --  Les trois contours vont de la tempe vers le nez pour l'oeil et le
   --  sourcil, du nez vers la commissure pour la bouche.
   function Abscisse (X : Integer) return Integer is
   begin
      if V (1) = 1 then return 319 - X; end if;
      return X;
   end Abscisse;

   --  Meme chemin d'ecriture LCD pour les trois elements du visage.
   procedure Point (T : Teinte) is
   begin
      Donnee (Palette (T).Fort);
      Donnee (Palette (T).Faible);
   end Point;

   --  On efface et redessine uniquement l'union des anciens et nouveaux
   --  segments. La bande du sourcil ne recouvre jamais celle de l'oeil.
   procedure Reperes (P : Expressions.Pose; Complet : Boolean) is
      A, B, H, U, L, Fin, M, X, T, D : Integer;
      W, Ancienne, Derniere : Integer;
      Ancien_Joint, Demi_Joint : Integer := 1;
      procedure Tracer (Levres : Boolean) is
      begin
         if not Complet and A = H and B = U
           and Ancien_Joint = Demi_Joint then return; end if;
         L := H; Fin := U; M := (H + U) / 2;
         if not Complet then
            if A < L then L := A; end if;
            if B > Fin then Fin := B; end if;
         end if;
         if Levres then
            Fenetre (Abscisse (X), 256 + L, 1, Fin - L + 1);
         else
            Fenetre (Abscisse (X), L, 1, Fin - L + 1);
         end if;
         for Y in L .. Fin loop
            if Y < H or Y > U then Point (Peau);
            elsif not Levres then Point (Sourcil);
            elsif abs (Y - M) <= Demi_Joint then Point (Joint);
            else Point (Levre);
            end if;
         end loop;
      end Tracer;
   begin
      if Complet or P.Sourcil_Y /= Courante.Sourcil_Y or P.Pente /= Courante.Pente then
         for J in 0 .. V (14) - 1 loop
            X := V (13) + J;
            T := Controle.Bord (102, J, V (14));
            D := Controle.Bord (103, J, V (14));
            Expressions.Sourcil (Courante, J, T, D, A, B);
            Expressions.Sourcil (P, J, T, D, H, U);
            Tracer (False);
         end loop;
      end if;
      if Complet or P.Lev_Sup /= Courante.Lev_Sup or P.Lev_Inf /= Courante.Lev_Inf
        or P.Sourire /= Courante.Sourire or P.Arrondi /= Courante.Arrondi then
         W := Expressions.Largeur_Bouche (P);
         Ancienne := Expressions.Largeur_Bouche (Courante);
         Derniere := W;
         if Ancienne > W then Derniere := Ancienne; end if;
         for J in 0 .. Derniere - 1 loop
            X := 319 - J;
            --  Un intervalle vide evite de lire au-dela du contour.
            if J < Ancienne then
               Expressions.Bouche (Courante, J, Ancienne, A, B, Ancien_Joint);
            else
               A := 215; B := 7; Ancien_Joint := -1;
            end if;
            if J < W then
               Expressions.Bouche (P, J, W, H, U, Demi_Joint);
            else
               H := 215; U := 7; Demi_Joint := -1;
            end if;
            Tracer (True);
         end loop;
      end if;
      Etat := Repos;
      PORT_C := Etat;
   end Reperes;

   procedure Afficher (P : Expressions.Pose; Complet : Boolean := False) is
      S : Segment;
      T : Teinte;
   begin
      if Complet then
         Nb_Colonnes := 0;
         Nb_Pixels := 0;
         Nb_Blancs := 0;
         Nb_Pupille := 0;
      end if;
      Reperes (P, Complet);
      if not Complet and P.Fermeture = Courante.Fermeture and P.X = Courante.X
        and P.Y = Courante.Y and P.Rayon = Courante.Rayon
        and P.Inclinaison = Courante.Inclinaison then
         Courante := P;
         return;
      end if;
      Configurer (P);
      Etat (A5) := Sonde;
      PORT_C := Etat;
      for J in 0 .. V (3) - 1 loop
         Calculer (J, P, Courante, Complet, S);
         if S.Premier <= S.Dernier then
            Fenetre (Abscisse (V (2) + J), V (4) + S.Premier,
                     1, S.Dernier - S.Premier + 1);
            for Y in S.Premier .. S.Dernier loop
               T := Couleur (S, Y);
               Point (T);
               if Complet then
                  Nb_Pixels := Nb_Pixels + 1;
                  if T = Blanc then Nb_Blancs := Nb_Blancs + 1;
                  elsif T = Pupille then Nb_Pupille := Nb_Pupille + 1;
                  end if;
               end if;
            end loop;
            if Complet then Nb_Colonnes := Nb_Colonnes + 1; end if;
         end if;
      end loop;
      Courante := P;
      Etat := Repos;
      PORT_C := Etat;
   end Afficher;

   procedure Installer is
      I : Integer := 16;
   begin
      for T in Teinte loop
         Palette (T) := (Profil.Donnees (I), Profil.Donnees (I + 1));
         I := I + 2;
      end loop;
      Fond;
      Courante := Expressions.Repos;
      Autonome := True;
      Afficher (Courante, True);
   end Installer;

   procedure Cligner is
      Debut : Tic;
      T : Integer;
      F : constant Integer := Courante.Fermeture;
      P : Expressions.Pose := Courante;
      procedure Fermer (N : Integer) is
      begin
         P.Fermeture := N;
         Afficher (P);
      end Fermer;
   begin
      if F = 100 then return; end if;
      Debut := Heure;
      loop
         T := Integer (Ecoule (Debut) / 50);
         exit when T >= 100;
         Fermer (F + (100 - F) * T / 100);
      end loop;
      Fermer (100);
      Attendre (40);
      Debut := Heure;
      loop
         T := Integer (Ecoule (Debut) / 50);
         exit when T >= 175;
         Fermer (100 - (100 - F) * T / 175);
      end loop;
      Fermer (F);
   end Cligner;

   procedure Envoyer (B : Octet) is
   begin
      while (Status / 32) mod 2 = 0 loop null; end loop;
      Data := B;
   end Envoyer;

   --  ! : compteurs logiciels du dernier trace complet (pas de lecture LCD).
   procedure Bilan is
      procedure Mot (N : Integer) is
      begin
         Envoyer (Octet (N / 256));
         Envoyer (Octet (N mod 256));
      end Mot;
   begin
      Envoyer (16#45#);
      Envoyer (Profil.Donnees (1));
      Mot (Nb_Colonnes);
      Mot (Nb_Pixels);
      Mot (Nb_Blancs);
      Mot (Nb_Pupille);
   end Bilan;

   procedure Recevoir is
      Debut : constant Tic := Heure;
      Bon : Boolean := True;
      B : Octet;
      S1, S2 : Integer := 0;
      procedure Lire is
         S : Octet;
      begin
         loop
            S := Status;
            if Ecoule (Debut) >= 50000 then
               Bon := False; return;
            end if;
            exit when S >= 128;
         end loop;
         B := Data;
         if (S / 4) mod 8 /= 0 then Bon := False; end if;
      end Lire;
   begin
      Envoyer (16#56#); -- V, pret
      Lire;
      if not Bon or else B /= 16#A5# then Envoyer (21); return; end if;
      for K in Candidat'Range loop
         Lire;
         if not Bon then Envoyer (21); return; end if;
         Candidat (K) := B;
         S1 := (S1 + Integer (B)) mod 251;
         S2 := (S2 + S1) mod 251;
      end loop;
      Lire;
      if not Bon or else Integer (B) /= S1 then Envoyer (21); return; end if;
      Lire;
      if not Bon or else Integer (B) /= S2 or else
         not Controle.Valide (Candidat) then
         Envoyer (21); return;
      end if;
      Profil.Donnees := Candidat;
      Installer;
      if V (1) = 0 then Envoyer (16#47#); else Envoyer (16#44#); end if;
   end Recevoir;

   --  @ demande une preparation. Aucun changement avant le top commun.
   procedure Animation (Etendue : Boolean) is
      Debut_Trame : constant Tic := Heure;
      B : Octet;
      S1, S2 : Integer := 0;
      Bon : Boolean := True;
      T : Expressions.Trame;
      P : Expressions.Pose;
      procedure Lire is
         S : Octet;
      begin
         loop
            S := Status;
            if Ecoule (Debut_Trame) >= 50000 then
               Bon := False; return;
            end if;
            exit when S >= 128;
         end loop;
         B := Data;
         if (S / 4) mod 8 /= 0 then Bon := False; end if;
      end Lire;
   begin
      Envoyer (16#52#);
      Envoyer (Profil.Donnees (1));
      T (10) := 0;
      for I in T'Range loop
         exit when I = 10 and not Etendue;
         Lire;
         if not Bon then Envoyer (21); return; end if;
         T (I) := B;
         S1 := (S1 + Integer (B)) mod 251;
         S2 := (S2 + S1) mod 251;
      end loop;
      Lire;
      if not Bon or else Integer (B) /= S1 then Envoyer (21); return; end if;
      Lire;
      if not Bon or else Integer (B) /= S2 or else not Expressions.Valide (T) then
         Envoyer (21); return;
      end if;
      Envoyer (16#50#);
      Lire;
      if not Bon or else (B /= 16#47# and B /= 16#42# and B /= 16#5A#) then
         Envoyer (21); return;
      end if;
      Autonome := B = 16#5A#;
      if Autonome then P := Expressions.Repos;
      else P := Expressions.Decoder (T);
      end if;
      Afficher (P);
      if B = 16#42# then Cligner; end if;
      Envoyer (6);
   end Animation;

begin
   Initialiser;
   if not Controle.Valide (Profil.Donnees) then
      loop null; end loop;
   end if;
   Installer;
   Enabled := 0;
   Status := 0;
   Div_H := 0;
   Div_L := 25;
   Format := 6;
   Enabled := 16#18#;
   Debut := Heure;
   loop
      if Status >= 128 then
         Requete := Data;
         if Requete = 16#76# then
            Envoyer (16#34#);
            Envoyer (Profil.Donnees (1));
         elsif Requete = 16#21# then
            Bilan;
         elsif Requete = 16#40# or Requete = 16#26# then
            Animation (Requete = 16#26#);
            Quarts := 0;
            Debut := Heure;
         elsif Requete = 16#3F# then
            Recevoir;
            Quarts := 0;
            Debut := Heure;
         end if;
      elsif Ecoule (Debut) >= 15625 then
         Debut := Heure;
         if Autonome and V (12) /= 0 then
            Quarts := Quarts + 1;
            if Quarts >= 4 * V (12) then
               Cligner;
               Quarts := 0;
               Debut := Heure;
            end if;
         end if;
      end if;
   end loop;
end UNO_Visage;
