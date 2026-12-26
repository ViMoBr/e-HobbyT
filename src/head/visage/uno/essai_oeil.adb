--  Arduino UNO R3, ATmega328P 16 MHz, shield ILI9488 parallele 8 bits.
--  Seul ce fichier utilise les extensions de GNAT et les types modulaires.
with System;
with Oeil; use Oeil;
procedure Essai_Oeil is
   Face : constant Cote := Gauche;  --  vu de face
   Orientation : constant := 16#48#;  --  MADCTL portrait, BGR

   type Octet is mod 256;
   type Mot is mod 65536;
   DDR_B, PORT_B, DDR_C, PORT_C, DDR_D, PORT_D : Octet;
   TCCR1A, TCCR1B, TCNT1L, TCNT1H : Octet;
   pragma Volatile (DDR_B);
   pragma Volatile (PORT_B);
   pragma Volatile (DDR_C);
   pragma Volatile (PORT_C);
   pragma Volatile (DDR_D);
   pragma Volatile (PORT_D);
   pragma Volatile (TCCR1A);
   pragma Volatile (TCCR1B);
   pragma Volatile (TCNT1L);
   pragma Volatile (TCNT1H);
   for DDR_B'Address  use System'To_Address (16#24#);
   for PORT_B'Address use System'To_Address (16#25#);
   for DDR_C'Address  use System'To_Address (16#27#);
   for PORT_C'Address use System'To_Address (16#28#);
   for DDR_D'Address  use System'To_Address (16#2A#);
   for PORT_D'Address use System'To_Address (16#2B#);
   for TCCR1A'Address use System'To_Address (16#80#);
   for TCCR1B'Address use System'To_Address (16#81#);
   for TCNT1L'Address use System'To_Address (16#84#);
   for TCNT1H'Address use System'To_Address (16#85#);

   --  Timer 1 libre, 16 us par pas. Lire le poids faible en premier.
   function Heure return Mot is
      L : constant Octet := TCNT1L;
      H : constant Octet := TCNT1H;
   begin
      return Mot (H) * 256 + Mot (L);
   end Heure;

   procedure Attendre (Ms : Positive) is
      Debut : constant Mot := Heure;
      Duree : constant Mot := Mot (Ms) * 62 + Mot (Ms / 2);
   begin
      while Heure - Debut < Duree loop
         null;
      end loop;
   end Attendre;

   --  A0..A4 = RD, WR, RS, CS, RESET. RD reste haut.
   --  D8,D9 = bits 0,1. D2..D7 = bits 2..7. D0,D1 restent libres.
   --  D10 = SD_SS haut. D11..D13 (SD_DI, SD_DO, SD_SCK) en entree.
   --  A5 = PC5, mesure de la duree d'une pose. Mettre Sonde a 0
   --  pour laisser A5 en entree. Tous les acces LCD conservent PC5.
   Sonde        : constant Octet := 16#20#;
   Mesure       : Octet := 0;
   SD_Inactive  : constant Octet := 16#04#;
   Commande_LCD : constant Octet := 16#13#;
   Donnee_LCD   : constant Octet := 16#17#;
   Repos        : constant Octet := 16#1F#;

   procedure Ecrire (V, Mode : Octet) is
   begin
      PORT_D := (PORT_D and 3) or (V and 16#FC#);
      PORT_B := SD_Inactive or (V and 3);
      PORT_C := Mode - 2;
      PORT_C := Mode;
   end Ecrire;
   pragma Inline (Ecrire);

   procedure Commande (V : Octet) is
   begin
      PORT_C := Commande_LCD or Mesure;
      Ecrire (V, Commande_LCD or Mesure);
      PORT_C := Donnee_LCD or Mesure;
   end Commande;

   procedure Donnee (V : Octet) is
   begin
      Ecrire (V, Donnee_LCD or Mesure);
   end Donnee;
   pragma Inline (Donnee);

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
      DDR_C := 16#1F# or Sonde;
      PORT_B := SD_Inactive;
      DDR_B := 16#07#;
      DDR_D := DDR_D or 16#FC#;
      Attendre (10);
      PORT_C := 16#0F#;
      Attendre (20);
      PORT_C := Repos;
      Attendre (150);
      Commande (16#01#); Attendre (150);
      Commande (16#11#); Attendre (150);
      Commande (16#3A#); Donnee (16#55#);  -- RGB565 sur bus 8080
      Commande (16#36#); Donnee (Orientation);
      Commande (16#B6#); Donnee (2); Donnee (2); Donnee (16#3B#);
      Commande (16#13#);
      PORT_C := Repos;
   end Initialiser;

   type Paire is record
      Fort, Faible : Octet;
   end record;
   Palette : constant array (Teinte) of Paire :=
     (Peau    => (16#F6#, 16#B8#), Trait   => (16#63#, 16#0C#),
      Blanc   => (16#FF#, 16#FF#), Anneau  => (16#3A#, 16#4A#),
      Iris    => (16#7D#, 16#38#), Pupille => (16#08#, 16#41#),
      Reflet  => (16#CE#, 16#FD#));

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
      PORT_C := Repos;
   end Fond;

   procedure Afficher (P : Pose) is
      Pixels : Ligne;
      Couleur : Paire;
   begin
      Mesure := Sonde;
      PORT_C := Repos or Mesure;
      Preparer (Face, P);
      if Face = Gauche then
         Fenetre (182, 165, 80, 64);
      else
         Fenetre (58, 165, 80, 64);
      end if;
      for Y in Rangee loop
         Dessiner (Y, Pixels);
         for X in Colonne loop
            Couleur := Palette (Pixels (X));
            Donnee (Couleur.Fort);
            Donnee (Couleur.Faible);
         end loop;
      end loop;
      Mesure := 0;
      PORT_C := Repos;
   end Afficher;

   P : Pose := (0, 0, 0, 0, 0);

   procedure Cligner is
      Debut : Mot;
      T : Integer;
   begin
      --  80 ms de fermeture, 40 ms ferme, 140 ms de reouverture.
      --  Mesure ecoulee, pour sauter une pose si l'affichage est lent.
      Debut := Heure;
      loop
         T := Integer ((Heure - Debut) / 50);  -- 0,8 ms par unite
         exit when T >= 100;
         P.Fermeture := T;
         Afficher (P);
      end loop;
      P.Fermeture := 100;
      Afficher (P);
      Attendre (40);
      Debut := Heure;
      loop
         T := Integer ((Heure - Debut) / 50);
         exit when T >= 175;
         P.Fermeture := 100 - T * 4 / 7;
         Afficher (P);
      end loop;
      P.Fermeture := 0;
      Afficher (P);
   end Cligner;

   procedure Regarder (X, Y, R, Angle : Integer) is
   begin
      P := (Angle, 0, X, Y, R);
      Afficher (P);
      Attendre (700);
   end Regarder;
begin
   Initialiser;
   Fond;
   loop
      Regarder (0, 0, 0, 0);
      Regarder (-12, 0, 0, 0);
      Regarder (12, 0, 0, 0);
      Regarder (0, -5, 3, 0);
      Cligner;
      Regarder (0, 4, -3, 0);
      Regarder (0, 0, 0, 8);
      Regarder (0, 0, 0, -8);
      Regarder (0, 0, 0, 0);
      Cligner;
   end loop;
end Essai_Oeil;
