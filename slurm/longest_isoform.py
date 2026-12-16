#!/usr/bin/env python3
"""Garde la plus longue protéine de chaque gène et renomme les en-têtes.

NCBI donne toutes les isoformes d'un gène : OrthoFinder les prendrait pour des
copies différentes et ne trouverait presque aucun gène en copie unique.

usage : python3 longest_isoform.py proteines.faa annotation.gff Genre.espece sortie.fa
en-tête produit : >Genre.espece_XP_012345678.1  (format de l'Example_2 du TP)
"""
import re
import sys

faa, gff, espece, sortie = sys.argv[1:5]

# 1. Protéine -> gène, d'après les lignes CDS du GFF (identifiant GeneID)
gene_de = {}
for ligne in open(gff):
    if "\tCDS\t" in ligne and "protein_id=" in ligne:
        prot = re.search(r"protein_id=([^;\n]+)", ligne).group(1)
        gene = re.search(r"GeneID:(\d+)", ligne)
        gene_de[prot] = gene.group(1) if gene else prot

# 2. Lecture des protéines
seqs = {}
for ligne in open(faa):
    if ligne.startswith(">"):
        nom = ligne[1:].split()[0]
        seqs[nom] = []
    else:
        seqs[nom].append(ligne.strip())

# 3. La plus longue protéine de chaque gène
meilleure = {}
for nom, morceaux in seqs.items():
    seq = "".join(morceaux)
    gene = gene_de.get(nom, nom)
    if gene not in meilleure or len(seq) > len(meilleure[gene][1]):
        meilleure[gene] = (nom, seq)

with open(sortie, "w") as out:
    for nom, seq in meilleure.values():
        out.write(f">{espece}_{nom}\n{seq}\n")

print(f"{espece} : {len(seqs)} protéines -> {len(meilleure)} gènes")
