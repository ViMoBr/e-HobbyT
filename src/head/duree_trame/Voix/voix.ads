--  SPDX-License-Identifier: GPL-2.0-only
--  ATmega328P, 16 MHz. Deux points d'entree pour le demarrage AVR-libc.
package Voix is
   procedure Lancer;
   pragma Export (C, Lancer, "main");

   procedure Echantillon;
   pragma Export (C, Echantillon, "__vector_11");
   pragma Machine_Attribute (Echantillon, "signal");
end Voix;
