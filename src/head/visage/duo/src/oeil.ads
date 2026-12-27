package Oeil is
   type Teinte is (Peau, Trait, Blanc, Anneau, Iris, Pupille, Reflet,
                   Sourcil, Levre, Joint);
   for Teinte'Size use 8;

   --  Les ordonnees sont relatives au bord haut de la fenetre de l'oeil.
   type Segment is record
      Haut, Bas, DX : Integer;
      Premier, Dernier : Integer;
   end record;

   procedure Configurer;
   procedure Calculer (J, Fermeture, Avant : in Integer;
                       Complet : in Boolean; S : out Segment);
   function Couleur (S : Segment; Y : Integer) return Teinte;
end Oeil;
