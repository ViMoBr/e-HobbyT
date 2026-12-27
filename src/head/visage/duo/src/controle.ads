with Profil;
package Controle is
   function Valide (A : Profil.Tableau) return Boolean;
   --  Base = 36/37, 102/103 ou 168/169. Echantillonner au centre.
   function Bord (Base, J, Largeur : Integer) return Integer;
end Controle;
