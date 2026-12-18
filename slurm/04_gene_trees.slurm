#!/bin/bash
#SBATCH --job-name=gene_trees
#SBATCH --output=logs/%x_%A_%a.out
#SBATCH --error=logs/%x_%A_%a.err
#SBATCH --array=1-50
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G

# Étape 2a — Un alignement (MAFFT) et un arbre (IQ-TREE) par orthogroupe en copie unique
# (adapté de l'Example_5 du TP)
# Entrée : data/single_copy/*.fa (un FASTA par orthogroupe en copie unique, écrit par 03)
# Sortie : results/gene_trees/alignements/OGxxxx.aln
#          results/gene_trees/arbres/OGxxxx.treefile
#
# Job array : 50 tâches en parallèle, chacune traite 1 gène sur 50.
# Relancer le script ne refait pas les arbres déjà construits.
# Lancement depuis la racine du projet : sbatch slurm/04_gene_trees.slurm

. /local/env/envconda.sh
conda activate ~/env_emp

# IQ-TREE s'appelle iqtree3, iqtree2 ou iqtree selon la version installée
IQTREE=$(command -v iqtree3 || command -v iqtree2 || command -v iqtree)
if ! command -v mafft > /dev/null || [ -z "$IQTREE" ]; then
    echo "MAFFT ou IQ-TREE manquant. L'installer une fois sur la frontale :"
    echo "  . /local/env/envconda.sh && conda install -p ~/env_emp -c bioconda -c conda-forge mafft iqtree --yes"
    exit 1
fi

INDIR=data/single_copy
if [ -z "$(ls $INDIR/*.fa 2> /dev/null)" ]; then
    echo "ERREUR : aucun fichier dans $INDIR. Lancer d'abord :"
    echo "  python3 scripts/single_copy_fasta.py results/orthofinder/Results_*/Orthogroups/Orthogroups.tsv data/proteomes data/single_copy"
    exit 1
fi
mkdir -p results/gene_trees/alignements results/gene_trees/arbres

# Les gènes de cette tâche : le 1er, le 51e, le 101e... pour la tâche 1, etc.
ls $INDIR/*.fa | awk -v t=$SLURM_ARRAY_TASK_ID 'NR % 50 == t % 50' | while read fichier; do
    ID=$(basename $fichier .fa)
    if [ -s results/gene_trees/arbres/$ID.treefile ]; then
        continue                                   # déjà fait
    fi
    echo "=== $ID"
    mafft --thread 2 --auto --anysymbol $fichier > results/gene_trees/alignements/$ID.aln 2> /dev/null
    $IQTREE -T 2 -s results/gene_trees/alignements/$ID.aln -m MFP -B 1000 \
        -pre results/gene_trees/arbres/$ID -quiet
done

echo "=== Tâche $SLURM_ARRAY_TASK_ID terminée"
