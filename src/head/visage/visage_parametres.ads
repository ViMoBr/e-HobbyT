--  e-HobbyT / Ada 83 / 480 x 320 / positive Y downwards
--  Angles in degrees, labial tensions in percent of R_CHEIL_X.
--  RGB components ordered red, green, blue.
package VISAGE_PARAMETRES is
   type REFERENCE is record
      R_EXO_X          : INTEGER range 40 .. 160;
      R_ENDO_X         : INTEGER range 10 .. 100;
      R_EYE_Y          : INTEGER range 60 .. 180;
      R_EXO_UTG_DX     : INTEGER range 0 .. 128;
      R_EXO_UTG_DY     : INTEGER range -128 .. 128;
      R_EXO_DTG_DX     : INTEGER range 0 .. 128;
      R_EXO_DTG_DY     : INTEGER range -128 .. 128;
      R_ENDO_UTG_DX    : INTEGER range 0 .. 128;
      R_ENDO_UTG_DY    : INTEGER range -128 .. 128;
      R_ENDO_DTG_DX    : INTEGER range 0 .. 128;
      R_ENDO_DTG_DY    : INTEGER range -128 .. 128;
      R_BEXT_X         : INTEGER range 40 .. 160;
      R_BINT_X         : INTEGER range 10 .. 100;
      R_BROW_Y         : INTEGER range 40 .. 140;
      R_BEXT_UTG_DX    : INTEGER range 0 .. 128;
      R_BEXT_UTG_DY    : INTEGER range -128 .. 128;
      R_BEXT_DTG_DX    : INTEGER range 0 .. 128;
      R_BEXT_DTG_DY    : INTEGER range -128 .. 128;
      R_BINT_UTG_DX    : INTEGER range 0 .. 128;
      R_BINT_UTG_DY    : INTEGER range -128 .. 128;
      R_BINT_DTG_DX    : INTEGER range 0 .. 128;
      R_BINT_DTG_DY    : INTEGER range -128 .. 128;
      R_CHEIL_X        : INTEGER range 20 .. 128;
      R_CHEIL_Y        : INTEGER range 140 .. 255;
      R_LSUP_Y         : INTEGER range 0 .. 320;
      R_LINF_Y         : INTEGER range 0 .. 320;
      R_CHEIL_UTG_DX   : INTEGER range 0 .. 128;
      R_CHEIL_UTG_DY   : INTEGER range -128 .. 128;
      R_CHEIL_DTG_DX   : INTEGER range 0 .. 128;
      R_CHEIL_DTG_DY   : INTEGER range -128 .. 128;
      R_LSUP_ANG       : INTEGER range -15 .. 15;
      R_LINF_ANG       : INTEGER range -15 .. 15;
      R_LSUP_TENSION   : INTEGER range 1 .. 200;
      R_LINF_TENSION   : INTEGER range 1 .. 200;
      R_TEMP_X         : INTEGER range 80 .. 240;
      R_TEMP_Y         : INTEGER range 40 .. 200;
      R_FRONT_TG_DX    : INTEGER range 0 .. 128;
      R_FRONT_TG_DY    : INTEGER range 0 .. 128;
      R_MENTON_TG_DX   : INTEGER range 0 .. 128;
      R_MENTON_TG_DY   : INTEGER range 0 .. 128;
      R_IRIS_R         : INTEGER range 5 .. 35;
      R_PUPIL_R        : INTEGER range 2 .. 30;
      R_RING           : INTEGER range 0 .. 8;
      R_REFLET         : INTEGER range 0 .. 100;
   end record;

   type VARIATION is record
      D_BROW_Y         : INTEGER range -40 .. 40;
      D_BROW_ANG       : INTEGER range -25 .. 25;
      D_EYE_CANT       : INTEGER range -15 .. 15;
      D_EYE_CLOSE      : INTEGER range 0 .. 100;
      D_LSUP_Y         : INTEGER range -128 .. 128;
      D_LINF_Y         : INTEGER range -128 .. 128;
      D_MOUTH_CURVE    : INTEGER range -30 .. 30;
      D_PUPIL_X        : INTEGER range -14 .. 14;
      D_PUPIL_Y        : INTEGER range -10 .. 10;
      D_PUPIL_R        : INTEGER range -8 .. 8;
   end record;

   type RGB is record
      RED, GREEN, BLUE : INTEGER range 0 .. 255;
   end record;

   type PALETTE is record
      IRIS, BACKGROUND, MOUTH, BROW : RGB;
   end record;

   MODELE : constant REFERENCE :=
     (
      R_EXO_X          => 100,
      R_ENDO_X         => 48,
      R_EYE_Y          => 130,
      R_EXO_UTG_DX     => 18,
      R_EXO_UTG_DY     => 90,
      R_EXO_DTG_DX     => 18,
      R_EXO_DTG_DY     => 8,
      R_ENDO_UTG_DX    => 18,
      R_ENDO_UTG_DY    => -8,
      R_ENDO_DTG_DX    => 18,
      R_ENDO_DTG_DY    => 44,
      R_BEXT_X         => 104,
      R_BINT_X         => 44,
      R_BROW_Y         => 100,
      R_BEXT_UTG_DX    => 0,
      R_BEXT_UTG_DY    => 58,
      R_BEXT_DTG_DX    => 70,
      R_BEXT_DTG_DY    => 5,
      R_BINT_UTG_DX    => 20,
      R_BINT_UTG_DY    => -5,
      R_BINT_DTG_DX    => 20,
      R_BINT_DTG_DY    => 5,
      R_CHEIL_X        => 62,
      R_CHEIL_Y        => 196,
      R_LSUP_Y         => 182,
      R_LINF_Y         => 212,
      R_CHEIL_UTG_DX   => 20,
      R_CHEIL_UTG_DY   => -8,
      R_CHEIL_DTG_DX   => 20,
      R_CHEIL_DTG_DY   => 8,
      R_LSUP_ANG       => 0,
      R_LINF_ANG       => 0,
      R_LSUP_TENSION   => 55,
      R_LINF_TENSION   => 120,
      R_TEMP_X         => 209,
      R_TEMP_Y         => 69,
      R_FRONT_TG_DX    => 35,
      R_FRONT_TG_DY    => 128,
      R_MENTON_TG_DX   => 64,
      R_MENTON_TG_DY   => 125,
      R_IRIS_R         => 16,
      R_PUPIL_R        => 9,
      R_RING           => 3,
      R_REFLET         => 70);

   COULEURS : constant PALETTE :=
     (
      IRIS             => (127, 166, 194),
      BACKGROUND       => (242, 214, 194),
      MOUTH            => (194, 139, 130),
      BROW             => (201, 163, 107));

   NEUTRE : constant VARIATION :=
     (
      D_BROW_Y         => 0,
      D_BROW_ANG       => 0,
      D_EYE_CANT       => 0,
      D_EYE_CLOSE      => 0,
      D_LSUP_Y         => 0,
      D_LINF_Y         => 0,
      D_MOUTH_CURVE    => 0,
      D_PUPIL_X        => 0,
      D_PUPIL_Y        => 0,
      D_PUPIL_R        => 0);

   EXPRESSION : constant VARIATION :=
     (
      D_BROW_Y         => 0,
      D_BROW_ANG       => -6,
      D_EYE_CANT       => 0,
      D_EYE_CLOSE      => 0,
      D_LSUP_Y         => 66,
      D_LINF_Y         => 102,
      D_MOUTH_CURVE    => 0,
      D_PUPIL_X        => 0,
      D_PUPIL_Y        => 0,
      D_PUPIL_R        => 0);
end VISAGE_PARAMETRES;
