#!/usr/bin/env python3
# Étape 2c : congruence entre les arbres de gènes et l'arbre de référence
#
# Pour chaque arbre de gène du dossier, on calcule la distance de Robinson-Foulds (RF)
# avec l'arbre de référence (arbre d'espèces d'OrthoFinder enraciné sur le xénope).
# RF = nombre de branches présentes dans un arbre et absentes de l'autre.
# RF = 0 : l'arbre de gène a la même topologie que l'arbre de référence.
#
# usage : python3 rf_distances.py dossier_arbres_genes arbre_reference.nwk sortie.tsv

import glob
import sys
from ete3 import Tree

dossier = sys.argv[1]
fichier_ref = sys.argv[2]
sortie = sys.argv[3]

# Arbre de référence : ses feuilles sont des noms d'espèces (ex. Zootoca_vivipara)
ref = Tree(fichier_ref, format=1)

resultats = open(sortie, "w")
resultats.write("gene\tRF\tRF_max\tcongruence\n")

congruences = []
for fichier in sorted(glob.glob(dossier + "/*.treefile")):
    gene = fichier.split("/")[-1].replace(".treefile", "")
    t = Tree(fichier)

    # Les feuilles de l'arbre de gène sont des noms de protéines (ex. Zootoca.vivipara_XP_034012345.1).
    # Pour comparer deux arbres, il faut les mêmes feuilles : on garde le nom de l'espèce,
    # ce qui est avant le premier "_", et on remet des "_" à la place des "." (Zootoca_vivipara).
    for feuille in t:
        feuille.name = feuille.name.split("_")[0].replace(".", "_")

    # Distance RF (fonction d'ETE3). unrooted_trees=True car les arbres d'IQ-TREE ne sont pas enracinés.
    rf, rf_max, communes, parts_t, parts_ref, ignore_t, ignore_ref = t.robinson_foulds(ref, unrooted_trees=True)

    # Congruence en % : 100 si les deux arbres sont identiques, 0 si aucune branche en commun
    congruence = 100 * (1 - rf / rf_max)
    congruences.append(congruence)

    resultats.write(f"{gene}\t{rf}\t{rf_max}\t{congruence:.1f}\n")

resultats.close()

# Résumé
identiques = sum(1 for c in congruences if c == 100)
print(f"{len(congruences)} arbres de gènes")
print(f"congruence moyenne : {sum(congruences) / len(congruences):.1f} %")
print(f"arbres identiques à la référence : {identiques}")
print(f"résultats dans {sortie}")
