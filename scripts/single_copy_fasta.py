#!/usr/bin/env python3
"""Écrit un fichier FASTA par orthogroupe en copie unique (exactement 1 gène chez
chaque espèce), à partir d'Orthogroups.tsv d'OrthoFinder et des protéomes.

Ne dépend pas des dossiers de séquences d'OrthoFinder, qui ne sont pas écrits par
toutes les versions ni dans tous les modes.

usage : python3 single_copy_fasta.py Orthogroups.tsv DOSSIER_PROTEOMES DOSSIER_SORTIE
"""
import glob
import os
import sys

tsv, dossier_prot, sortie = sys.argv[1:4]
os.makedirs(sortie, exist_ok=True)

# 1. Toutes les séquences des protéomes : identifiant -> séquence
seqs = {}
for fichier in glob.glob(os.path.join(dossier_prot, "*.fa")):
    nom = None
    for ligne in open(fichier):
        ligne = ligne.strip()
        if ligne.startswith(">"):
            nom = ligne[1:].split()[0]
            seqs[nom] = []
        elif nom:
            seqs[nom].append(ligne)

# 2. Orthogroupes en copie unique : une seule protéine dans chaque colonne d'espèce
n = 0
with open(tsv) as f:
    nb_especes = len(f.readline().rstrip("\n").split("\t")) - 1   # en-tête : Orthogroup, espèce 1, espèce 2...
    for ligne in f:
        champs = ligne.rstrip("\n").split("\t")
        og, genes = champs[0], champs[1:]
        if len(genes) != nb_especes or any(g == "" or "," in g for g in genes):
            continue                                              # espèce absente ou plusieurs copies
        with open(os.path.join(sortie, og + ".fa"), "w") as out:
            for g in genes:
                if g not in seqs:
                    sys.exit(f"ERREUR : {g} introuvable dans les protéomes de {dossier_prot}")
                out.write(f">{g}\n{''.join(seqs[g])}\n")
        n += 1

print(f"{nb_especes} espèces, {n} orthogroupes en copie unique écrits dans {sortie}")
