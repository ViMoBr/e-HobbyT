--  Noyau Ada 83. Les coordonnees sont vues par l'observateur.
package Oeil is
   type Cote is (Gauche, Droite);
   type Pose is record
      Inclinaison : Integer range -15 .. 15;
      Fermeture   : Integer range   0 .. 100;
      Regard_X    : Integer range -14 .. 14;
      Regard_Y    : Integer range -10 .. 10;
      Dilatation  : Integer range  -8 .. 8;
   end record;

   subtype Colonne is Integer range 0 .. 79;
   subtype Rangee  is Integer range 0 .. 63;
   type Teinte is (Peau, Trait, Blanc, Anneau, Iris, Pupille, Reflet);
   for Teinte'Size use 8;
   type Ligne is array (Colonne) of Teinte;
   pragma Pack (Ligne);

   --  Un seul oeil par carte. Preparer precede les 64 appels a Dessiner.
   procedure Preparer (Face : in Cote; P : in Pose);
   procedure Dessiner (Y : in Rangee; Pixels : out Ligne);
end Oeil;
