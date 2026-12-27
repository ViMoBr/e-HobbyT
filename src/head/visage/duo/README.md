# e-HobbyT · Deux Arduino UNO et deux dalles TFT

**R2a, essai sur matériel du 27 décembre 2026.** Les deux cartes affichent chacune leur moitié du visage. Le chargement USB permet de passer du profil `repos` aux yeux bleus au profil `sourire` aux yeux verts. Chaque carte cligne encore sur sa propre horloge.

![Visage au repos, simulation](exemples/repos.png)

Ouvrir [visage.html](visage.html) dans Firefox pour modifier les réglages. Conserver le JSON pour les retouches et exporter le fichier EHV1 pour les deux cartes.

Le sous-répertoire `duo` reprend les sources de l’essai R2a. Copier son contenu dans un répertoire de travail nommé `duo_visage_r2a`, voisin de `avr-gnat/` et du `src/` partagé de l’installation Ada pour Arduino. Ces dépendances externes ne sont pas incluses. Le chargeur Python utilise uniquement la bibliothèque standard de Linux.

[Compilation, câblage logique, trames et essais](LISEZ-MOI.md) · [Brochage du shield](../uno/README.md)
