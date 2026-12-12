// Perçages centrés sur l'origine XY, traversant la hauteur 0..h.
module grille(nx, ny, p, d, h) {
    for (i = [0:nx-1], j = [0:ny-1])
        translate([(i-(nx-1)/2)*p, (j-(ny-1)/2)*p, -0.1])
            cylinder(h=h+0.2, d=d);
}
