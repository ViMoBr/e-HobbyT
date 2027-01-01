--  SPDX-License-Identifier: GPL-2.0-only
--  Adaptation Ada 83 de Talkie, Copyright 2011 Peter Knight, GPLv2.
--  e-HobbyT. Un Uno R3 ou Nano classique dedie, sans noyau Arduino.
with System;
package body Voix is
   type Octet is range 0 .. 255;
   for Octet'Size use 8;
   type Court is range -128 .. 127;
   for Court'Size use 8;
   type Mot is range -32768 .. 32767;
   for Mot'Size use 16;
   type Large is range -2147483648 .. 2147483647;
   type Naturel_16 is range 0 .. 65535;
   for Naturel_16'Size use 16;

   function Shift_Right_Arithmetic (V : Mot; N : Natural) return Mot;
   function Shift_Right_Arithmetic (V : Large; N : Natural) return Large;
   pragma Import (Intrinsic, Shift_Right_Arithmetic);

   --  Adresses dans l'espace de donnees de l'ATmega328P.
   DDRD : Octet;  for DDRD use at System'To_Address (16#2A#);
   pragma Volatile (DDRD);
   TIFR1 : Octet;  for TIFR1 use at System'To_Address (16#36#);
   pragma Volatile (TIFR1);
   SREG : Octet;  for SREG use at System'To_Address (16#5F#);
   pragma Volatile (SREG);
   TIMSK1 : Octet;  for TIMSK1 use at System'To_Address (16#6F#);
   pragma Volatile (TIMSK1);
   TIMSK2 : Octet;  for TIMSK2 use at System'To_Address (16#70#);
   pragma Volatile (TIMSK2);
   TCCR1A : Octet;  for TCCR1A use at System'To_Address (16#80#);
   pragma Volatile (TCCR1A);
   TCCR1B : Octet;  for TCCR1B use at System'To_Address (16#81#);
   pragma Volatile (TCCR1B);
   TCNT1L : Octet;  for TCNT1L use at System'To_Address (16#84#);
   pragma Volatile (TCNT1L);
   TCNT1H : Octet;  for TCNT1H use at System'To_Address (16#85#);
   pragma Volatile (TCNT1H);
   OCR1AL : Octet;  for OCR1AL use at System'To_Address (16#88#);
   pragma Volatile (OCR1AL);
   OCR1AH : Octet;  for OCR1AH use at System'To_Address (16#89#);
   pragma Volatile (OCR1AH);
   TCCR2A : Octet;  for TCCR2A use at System'To_Address (16#B0#);
   pragma Volatile (TCCR2A);
   TCCR2B : Octet;  for TCCR2B use at System'To_Address (16#B1#);
   pragma Volatile (TCCR2B);
   OCR2B : Octet;  for OCR2B use at System'To_Address (16#B4#);
   pragma Volatile (OCR2B);
   UCSR0A : Octet;  for UCSR0A use at System'To_Address (16#C0#);
   pragma Volatile (UCSR0A);
   UCSR0B : Octet;  for UCSR0B use at System'To_Address (16#C1#);
   pragma Volatile (UCSR0B);
   UCSR0C : Octet;  for UCSR0C use at System'To_Address (16#C2#);
   pragma Volatile (UCSR0C);
   UBRR0L : Octet;  for UBRR0L use at System'To_Address (16#C4#);
   pragma Volatile (UBRR0L);
   UBRR0H : Octet;  for UBRR0H use at System'To_Address (16#C5#);
   pragma Volatile (UBRR0H);
   UDR0 : Octet;  for UDR0 use at System'To_Address (16#C6#);
   pragma Volatile (UDR0);

   type Trame is record
      Energie, Periode : Octet;  --  periode effective, zero pour le bruit
      K1, K2           : Mot;    --  Q15
      K3, K4, K5, K6, K7, K8, K9, K10 : Court;  --  Q7
      Duree            : Octet;  --  echantillons de 125 us, jamais zero
   end record;

   --  Un seul producteur (UART), un seul lecteur (interruption).
   --  Publier la case APRES l'ecriture complete. Indices atomiques sur 8 bits.
   type Anneau is array (Octet range 0 .. 7) of Trame;
   pragma Volatile_Components (Anneau);
   File : Anneau;
   Entree, Sortie, Purge, Termine, Manque : Octet;
   pragma Volatile (Entree);
   pragma Volatile (Sortie);
   pragma Volatile (Purge);
   pragma Volatile (Termine);
   pragma Volatile (Manque);

   --  Etat prive du generateur. Initialisation explicite dans Lancer.
   T : Trame;
   X0, X1, X2, X3, X4, X5, X6, X7, X8, X9 : Mot;
   Phase, Reste, Suivant : Octet;
   Bruit : Naturel_16;
   En_Cours : Boolean;

   Chirp : constant array (Octet range 0 .. 40) of Court :=
     (0,42,-44,50,-78,18,37,20,2,-31,-59,2,95,90,5,15,38,-4,-91,-91,
      -42,-35,-36,-4,37,43,34,33,15,-1,-8,-18,-19,-17,-9,-10,-6,0,3,2,1);

   --  Format d'origine : 14 octets utiles et la somme. Format a durees :
   --  un octet de duree de plus avant la somme. Les commandes 254 et 255
   --  restent courtes dans les deux cas. La purge choisit le format.
   type Paquet is array (Octet range 0 .. 15) of Octet;
   Duree_Usuelle : constant Octet := 200;  --  25 ms
   Etendu : Boolean;  --  programme principal seulement
   procedure Repos is
   begin
      X0 := 0; X1 := 0; X2 := 0; X3 := 0; X4 := 0;
      X5 := 0; X6 := 0; X7 := 0; X8 := 0; X9 := 0;
      Phase := 0; Bruit := 1; Reste := 0;
      Suivant := 128; En_Cours := False;
   end Repos;

   --  Division arrondie vers moins l'infini comme ASR, y compris si N < 0.
   --  Les produits Q7 ont la largeur de int sur l'AVR du Talkie original.
   function Q7 (K : Court; X : Mot) return Mot is
      N : constant Mot := Mot (K) * X;
   begin
      return Shift_Right_Arithmetic (N, 7);
   end Q7;

   function Q15 (K, X : Mot) return Mot is
      N : constant Large := Large (K) * Large (X);
   begin
      return Mot (Shift_Right_Arithmetic (N, 15));
   end Q15;
   pragma Inline (Q7, Q15);

   function Excitation return Mot is
      N : Mot;
      --  XOR 16#B800# apres decalage vers la droite. Seuls les bits
      --  15..11 changent. La table evite les types modulaires d'Ada 95.
      Masque : constant array (Naturel_16 range 0 .. 15) of Naturel_16 :=
        (23,22,21,20,19,18,17,16,31,30,29,28,27,26,25,24);
   begin
      if T.Periode = 0 then
         if Bruit mod 2 = 1 then
            Bruit := Masque (Bruit / 4096) * 2048 + (Bruit / 2) mod 2048;
         else
            Bruit := Bruit / 2;
         end if;
         if Bruit mod 2 = 0 then return -Mot (T.Energie); end if;
         return Mot (T.Energie);
      end if;
      Phase := Phase + 1;
      if Phase >= T.Periode then Phase := 0; end if;
      if Phase > Chirp'Last then return 0; end if;
      N := Mot (Chirp (Phase)) * Mot (T.Energie);
      return Shift_Right_Arithmetic (N, 8);
   end Excitation;

   function Filtrer return Octet is
      U : Mot;
   begin
      --  Chaque memoire X est remplacee juste apres sa derniere lecture.
      --  Entrelacer les deux trajets du treillis evite de sauver dix U.
      U := Excitation - Q7 (T.K10, X9);
      U := U - Q7 (T.K9, X8);
      X9 := X8 + Q7 (T.K9, U);
      U := U - Q7 (T.K8, X7);
      X8 := X7 + Q7 (T.K8, U);
      U := U - Q7 (T.K7, X6);
      X7 := X6 + Q7 (T.K7, U);
      U := U - Q7 (T.K6, X5);
      X6 := X5 + Q7 (T.K6, U);
      U := U - Q7 (T.K5, X4);
      X5 := X4 + Q7 (T.K5, U);
      U := U - Q7 (T.K4, X3);
      X4 := X3 + Q7 (T.K4, U);
      U := U - Q7 (T.K3, X2);
      X3 := X2 + Q7 (T.K3, U);
      U := U - Q15 (T.K2, X1);
      X2 := X1 + Q15 (T.K2, U);
      U := U - Q15 (T.K1, X0);
      if U > 511 then U := 511;
      elsif U < -512 then U := -512; end if;
      X1 := X0 + Q15 (T.K1, U);
      X0 := U;
      return Octet ((U + 512) / 4);
   end Filtrer;

   procedure Echantillon is
      I : Octet;
   begin
      --  Sortie avant les chemins de calcul de duree variable. Le calcul prepare le prochain top.
      OCR2B := Suivant;
      if Purge /= 0 then
         Sortie := Entree;
         Repos;
         Manque := 0; Termine := 0; Purge := 0;
         return;
      end if;
      if Reste = 0 then
         I := Sortie;
         if I = Entree then
            if En_Cours then Manque := 1; Repos; end if;
            return;
         end if;
         T := File (I);
         Sortie := (I + 1) mod 8;
         if T.Energie = 255 then
            Repos;
            Termine := 1;
            return;
         end if;
         Reste := T.Duree;
         En_Cours := True;
      end if;
      Suivant := Filtrer;
      Reste := Reste - 1;
   end Echantillon;

   procedure Emettre (C : Character) is
   begin
      while (UCSR0A / 32) mod 2 = 0 loop null; end loop;
      UDR0 := Character'Pos (C);
   end Emettre;


   procedure Publier (P : Paquet) is
      I, Apres, Duree : Octet;
      function Signe (V : Octet) return Court is
      begin
         if V < 128 then return Court (V); end if;
         return Court (Mot (V) - 256);
      end Signe;
      function Lire_Mot (Bas, Haut : Octet) return Mot is
      begin
         return Mot (Signe (Haut)) * 256 + Mot (Bas);
      end Lire_Mot;
   begin
      if P (0) = 254 then
         Purge := 1;
         while Purge /= 0 loop null; end loop;
         Etendu := P (1) = 1;
         if Etendu then Emettre ('E'); else Emettre ('R'); end if;
         return;
      end if;
      Duree := Duree_Usuelle;
      if Etendu and then P (0) /= 255 and then P (14) /= 0 then
         Duree := P (14);
      end if;
      I := Entree;
      Apres := (I + 1) mod 8;
      --  L'emetteur attend l'accuse avant d'envoyer le paquet suivant.
      while Apres = Sortie loop null; end loop;
      File (I) := (P (0), P (1), Lire_Mot (P (2), P (3)),
                   Lire_Mot (P (4), P (5)), Signe (P (6)), Signe (P (7)),
                   Signe (P (8)), Signe (P (9)), Signe (P (10)),
                   Signe (P (11)), Signe (P (12)), Signe (P (13)), Duree);
      Entree := Apres;
      if P (0) = 255 then
         while Termine = 0 loop null; end loop;
         Termine := 0;
         if Manque = 0 then Emettre ('.'); else Emettre ('?'); end if;
         Manque := 0;
      else
         Emettre ('+');
      end if;
   end Publier;

   procedure Lancer is
      P : Paquet;
      Position, C, Etat, Somme : Octet;
      Protege, Actif : Boolean;
   begin
      SREG := 0;
      Entree := 0; Sortie := 0; Purge := 0; Termine := 0; Manque := 0;
      Repos;
      Etendu := False;
      Actif := False; Protege := False; Position := 0; Somme := 0;

      --  16 MHz / (16 * 26) = 38461.54 bauds, 8N1. UART en scrutation.
      UCSR0A := 0; UBRR0H := 0; UBRR0L := 25;
      UCSR0C := 6; UCSR0B := 16#18#;

      --  PWM rapide OC2B, sans predivision, sur PD3 (D3).
      TIMSK2 := 0; TCCR2B := 0; TCCR2A := 0;
      OCR2B := 128; DDRD := 8;
      TCCR2A := 16#23#; TCCR2B := 1;

      --  Timer 1 CTC, compte de 0 a 1999, donc exactement 2000 cycles.
      TIMSK1 := 0; TCCR1B := 0; TCCR1A := 0;
      TCNT1H := 0; TCNT1L := 0;
      OCR1AH := 7; OCR1AL := 16#CF#;
      TIFR1 := 2; TIMSK1 := 2; TCCR1B := 9;
      SREG := 16#80#;  --  I=1, une seule fois. Pas de SEI dans l'ISR.

      loop
         Etat := UCSR0A;
         if Etat >= 128 then
            C := UDR0;
            if (Etat / 4) mod 8 /= 0 then  -- FE, DOR ou UPE
               Actif := False; Emettre ('!');
            elsif C = 255 then
               Position := 0; Somme := 0; Protege := False; Actif := True;
            elsif Actif then
               if Protege then
                  Protege := False;
                  if C > 1 then Actif := False; Emettre ('!');
                  else C := C + 254; end if;
               elsif C = 254 then
                  Protege := True;
               end if;
               if Actif and not Protege then
                  P (Position) := C;
                  Somme := Octet ((Mot (Somme) + Mot (C)) mod 256);
                  if Position = P'Last or else
                    (Position = 14 and then (not Etendu or else P (0) >= 254))
                  then
                     Actif := False;
                     if Somme /= 0 then Emettre ('!');
                     else Publier (P); end if;
                  else
                     Position := Position + 1;
                  end if;
               end if;
            end if;
         end if;
      end loop;
   end Lancer;
end Voix;
