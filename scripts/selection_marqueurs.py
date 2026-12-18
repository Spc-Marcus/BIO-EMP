#!/usr/bin/env python3
# Étape 3 : sélection des marqueurs (diapo 22 du TP)
#
# Pour chaque gène on regarde la distance RF de son arbre à l'arbre de référence (étape 2c),
# le nombre d'espèces et la longueur de son alignement (étape 2a).
# On trace la distribution de chacun, puis on garde les gènes qui passent les seuils.
# La liste des gènes gardés sert pour l'étape 4.
#
# usage : python3 selection_marqueurs.py rf_distances.tsv dossier_alignements dossier_sortie

import sys
import matplotlib
matplotlib.use("Agg")    # pas d'écran sur le cluster, les figures vont directement dans des fichiers
import matplotlib.pyplot as plt

fichier_rf = sys.argv[1]
dossier_aln = sys.argv[2]
sortie = sys.argv[3]

# Seuils, choisis en regardant les distributions
LONGUEUR_MIN = 100     # acides aminés : en dessous, trop peu de sites pour un arbre fiable
NB_ESPECES_MIN = 16    # on a gardé les orthogroupes en copie unique chez les 16 espèces
# Pas de seuil sur la distance RF : écarter les gènes qui ne ressemblent pas à l'arbre
# de référence rendrait l'arbre final forcément proche de la référence.


# 1. Lecture des distances RF (colonnes : gene, RF, RF_max, congruence)
genes = []
rf = {}
for ligne in open(fichier_rf).readlines()[1:]:
    colonnes = ligne.split("\t")
    gene = colonnes[0]
    genes.append(gene)
    rf[gene] = int(colonnes[1])


# 2. Nombre d'espèces et longueur de chaque alignement
nb_especes = {}
longueur = {}
for gene in genes:
    nb_sequences = 0
    premiere_sequence = ""
    for ligne in open(dossier_aln + "/" + gene + ".aln"):
        ligne = ligne.strip()
        if ligne.startswith(">"):
            nb_sequences = nb_sequences + 1
        elif nb_sequences == 1:
            premiere_sequence = premiere_sequence + ligne
    nb_especes[gene] = nb_sequences
    # dans un alignement, toutes les séquences ont la même longueur
    longueur[gene] = len(premiere_sequence)


# 3. Sélection
gardes = []
trop_courts = 0
especes_manquantes = 0

tableau = open(sortie + "/marqueurs.tsv", "w")
tableau.write("gene\tnb_especes\tlongueur\tRF\tgarde\n")
for gene in genes:
    garde = "oui"
    if longueur[gene] < LONGUEUR_MIN:
        garde = "non"
        trop_courts = trop_courts + 1
    if nb_especes[gene] < NB_ESPECES_MIN:
        garde = "non"
        especes_manquantes = especes_manquantes + 1
    if garde == "oui":
        gardes.append(gene)
    tableau.write(f"{gene}\t{nb_especes[gene]}\t{longueur[gene]}\t{rf[gene]}\t{garde}\n")
tableau.close()

liste = open(sortie + "/marqueurs_selectionnes.txt", "w")
for gene in gardes:
    liste.write(gene + "\n")
liste.close()


# 4. Les trois distributions de la diapo 22, une figure chacune

# distance RF : que des valeurs paires entre 0 et 26, une barre par valeur
plt.figure()
plt.hist(list(rf.values()), bins=range(0, 29, 2), align="left", rwidth=0.8)
plt.xlabel("distance RF à l'arbre de référence")
plt.ylabel("nombre de gènes")
plt.savefig(sortie + "/distribution_rf.png", dpi=150)

# nombre d'espèces : axe de 1 à 16 pour voir où se placent les marqueurs
plt.figure()
plt.hist(list(nb_especes.values()), bins=range(1, 18), align="left", rwidth=0.8)
plt.xlim(0.5, 16.5)
plt.xlabel("nombre d'espèces par marqueur")
plt.ylabel("nombre de gènes")
plt.savefig(sortie + "/distribution_especes.png", dpi=150)

# longueur des alignements, avec le seuil en pointillés
plt.figure()
plt.hist(list(longueur.values()), bins=50)
plt.axvline(LONGUEUR_MIN, color="black", linestyle="--")
plt.xlabel("longueur de l'alignement (acides aminés)")
plt.ylabel("nombre de gènes")
plt.savefig(sortie + "/distribution_longueurs.png", dpi=150)


# 5. Résumé
print(len(genes), "gènes au départ")
print("écartés car alignement de moins de", LONGUEUR_MIN, "acides aminés :", trop_courts)
print("écartés car moins de", NB_ESPECES_MIN, "espèces :", especes_manquantes)
print("gènes gardés :", len(gardes))
print("longueur des alignements : de", min(longueur.values()), "à", max(longueur.values()), "acides aminés")
