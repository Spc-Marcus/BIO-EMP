#!/bin/bash
#SBATCH --job-name=congruence
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=01:00:00

# Étape 2c : distance RF entre chaque arbre de gène et l'arbre de référence
# usage (depuis la racine du projet) : sbatch slurm/06_congruence.slurm

# dossier des arbres de gènes (étape 2a), arbre de référence, fichier de résultats
INDIR=results/gene_trees/arbres
REF=results/arbre_reference.nwk
OUT=results/congruence/rf_distances.tsv

# ETE3 est dans l'environnement du TP (Example_0)
. /local/env/envconda.sh
conda activate ~/EMP_env1

mkdir -p results/congruence
python3 scripts/rf_distances.py $INDIR $REF $OUT
