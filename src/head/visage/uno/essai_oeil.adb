--  Arduino UNO R3, ATmega328P 16 MHz, shield ILI9488 parallele 8 bits.
--  Ada 83. Les adresses des registres et leur volatilite dependent de GNAT.
with System;
with Oeil; use Oeil;
procedure Essai_Oeil is
   Face : constant Cote := Gauche;  --  vu de face
   Orientation : constant := 16#48#;  --  MADCTL portrait, BGR

   type Octet is range 0 .. 255;
   for Octet'Size use 8;
   type Tic is range 0 .. 65_535;

   --  PC0 a PC5, dans l'ordre des bits du port C de l'AVR.
   type Broche is (RD, WR, RS, CS, RST, A5, PC6, PC7);
   type Signaux is array (Broche) of Boolean;
   pragma Pack (Signaux);
   for Signaux'Size use 8;

   DDR_B, PORT_B, DDR_D, PORT_D : Octet;
   DDR_C, PORT_C : Signaux;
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
   for DDR_B  use at System'To_Address (16#24#);
   for PORT_B use at System'To_Address (16#25#);
   for DDR_C  use at System'To_Address (16#27#);
   for PORT_C use at System'To_Address (16#28#);
   for DDR_D  use at System'To_Address (16#2A#);
   for PORT_D use at System'To_Address (16#2B#);
   for TCCR1A use at System'To_Address (16#80#);
   for TCCR1B use at System'To_Address (16#81#);
   for TCNT1L use at System'To_Address (16#84#);
   for TCNT1H use at System'To_Address (16#85#);

   --  SD_SS sur D10 reste haut. D11..D13 restent en entree.
   SD_Inactive : constant Octet := 4;
   Sonde : constant Boolean := True;
   Repos : constant Signaux := (RD .. RST => True, others => False);
   Sans_WR : constant Signaux := (WR => False, others => True);
   Etat : Signaux := Repos;

   type Paire is record
      Fort, Faible : Octet;
   end record;
   Palette : constant array (Teinte) of Paire :=
     (Peau    => (16#F6#, 16#B8#), Trait   => (16#63#, 16#0C#),
      Blanc   => (16#FF#, 16#FF#), Anneau  => (16#3A#, 16#4A#),
      Iris    => (16#7D#, 16#38#), Pupille => (16#08#, 16#41#),
      Reflet  => (16#CE#, 16#FD#));

   P : Pose := (0, 0, 0, 0, 0);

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
      DDR_C := (RD .. RST => True, A5 => Sonde, others => False);
      PORT_B := SD_Inactive;
      DDR_B := 16#07#;
      DDR_D := 16#FC# + (DDR_D mod 4);
      Attendre (10);
      PORT_C := (RD .. CS => True, others => False);
      Attendre (20);
      PORT_C := Repos;
      Attendre (150);
      Commande (16#01#); Attendre (150);
      Commande (16#11#); Attendre (150);
      Commande (16#3A#); Donnee (16#55#);  -- RGB565 sur bus 8080
      Commande (16#36#); Donnee (Orientation);
      Commande (16#B6#); Donnee (2); Donnee (2); Donnee (16#3B#);
      Commande (16#13#);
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

   procedure Afficher (P : Pose) is
      Pixels : Ligne;
      Couleur : Paire;
   begin
      Etat (A5) := Sonde;
      PORT_C := Etat;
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
      Etat := Repos;
      PORT_C := Etat;
   end Afficher;

   procedure Cligner is
      Debut : Tic;
      T : Integer;
   begin
      --  80 ms de fermeture, 40 ms ferme, 140 ms de reouverture.
      --  Mesure ecoulee, pour sauter une pose si l'affichage est lent.
      Debut := Heure;
      loop
         T := Integer (Ecoule (Debut) / 50);  -- 0,8 ms par unite
         exit when T >= 100;
         P.Fermeture := T;
         Afficher (P);
      end loop;
      P.Fermeture := 100;
      Afficher (P);
      Attendre (40);
      Debut := Heure;
      loop
         T := Integer (Ecoule (Debut) / 50);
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
