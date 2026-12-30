# GNAT natif (paquet gnat). Aucune bibliotheque hors norme Ada 83.
OPTIONS := -gnat83 -gnato -O2
PROGRAMMES := ecrire_phonemes ecrire_pho verifier_regles
.PHONY: all test clean
all:
	for p in $(PROGRAMMES); do gnatmake -q $(OPTIONS) $$p || exit 1; done
test: all
	./verifier_regles
clean:
	rm -f *.o *.ali $(PROGRAMMES)
