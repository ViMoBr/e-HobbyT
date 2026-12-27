with Profil;
package Expressions is
   --  Vue de face. Les deplacements sont exprimes en pixels.
   type Pose is record
      X, Y, Rayon, Fermeture, Inclinaison : Integer;
      Sourcil_Y, Pente, Lev_Sup, Lev_Inf, Sourire, Arrondi : Integer;
   end record;
   type Trame is array (0 .. 10) of Profil.Octet;
   pragma Pack (Trame);
   function Repos return Pose;
   function Valide (T : Trame) return Boolean;
   function Decoder (T : Trame) return Pose;
   function Decalage (J, Largeur, Amplitude : Integer) return Integer;
   procedure Sourcil (P : in Pose; J, L, U : in Integer;
                      Haut, Bas : out Integer);
   function Largeur_Bouche (P : Pose) return Integer;
   --  Demi_Joint = -1 indique une colonne entierement labiale.
   procedure Bouche (P : in Pose; J, Largeur : in Integer;
                     Haut, Bas, Demi_Joint : out Integer);
end Expressions;
