#!/bin/bash
#SBATCH --job-name=selection
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=01:00:00

# Étape 3 : distributions et sélection des marqueurs pour l'étape 4
# usage (depuis la racine du projet) : sbatch slurm/07_selection.slurm

# distances RF (étape 2c), alignements (étape 2a), dossier de sortie
RF=results/congruence/rf_distances.tsv
ALN=results/gene_trees/alignements
OUT=results/selection

# matplotlib est installé dans l'environnement du TP
. /local/env/envconda.sh
conda activate ~/EMP_env1

mkdir -p $OUT
python3 scripts/selection_marqueurs.py $RF $ALN $OUT
