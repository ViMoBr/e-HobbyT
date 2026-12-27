with Profil;
package Expressions is
   --  Vue de face. Les deplacements sont exprimes en pixels.
   type Pose is record
      X, Y, Rayon, Fermeture, Inclinaison : Integer;
      Sourcil_Y, Pente, Lev_Sup, Lev_Inf, Sourire : Integer;
   end record;
   type Trame is array (0 .. 9) of Profil.Octet;
   pragma Pack (Trame);
   function Repos return Pose;
   function Valide (T : Trame) return Boolean;
   function Decoder (T : Trame) return Pose;
   function Decalage (J, Largeur, Amplitude : Integer) return Integer;
   procedure Sourcil (P : in Pose; J, L, U : in Integer;
                      Haut, Bas : out Integer);
   procedure Bouche (P : in Pose; J, L, U : in Integer;
                     Haut, Bas : out Integer);
end Expressions;
