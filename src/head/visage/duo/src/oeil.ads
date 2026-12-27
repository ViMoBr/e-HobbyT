with Expressions;
package Oeil is
   type Teinte is (Peau, Trait, Blanc, Anneau, Iris, Pupille, Reflet,
                   Sourcil, Levre, Joint);
   for Teinte'Size use 8;
   type Segment is record
      Haut, Bas, DX : Integer;
      Premier, Dernier : Integer;
   end record;
   procedure Configurer (P : Expressions.Pose);
   procedure Calculer (J : in Integer; P, Avant : in Expressions.Pose;
                       Complet : in Boolean; S : out Segment);
   function Couleur (S : Segment; Y : Integer) return Teinte;
end Oeil;
