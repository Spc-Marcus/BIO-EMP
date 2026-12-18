#!/bin/bash
#SBATCH --job-name=orthofinder
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
#SBATCH --cpus-per-task=16
#SBATCH --mem=32G
#SBATCH --time=24:00:00

# Étape 1 — Inférence des orthologies avec OrthoFinder (commande du TP)
# Entrée  : data/proteomes/*.fa
# Sortie  : results/orthofinder/Results_*/
#           data/single_copy/OGxxxxxxx.fa (un FASTA par orthogroupe en copie unique)
# Lancement depuis la racine du projet : sbatch slurm/03_orthofinder.slurm
# Attention : OrthoFinder refuse un dossier de sortie qui existe déjà.
#             Pour relancer : rm -rf results/orthofinder

. /local/env/envconda.sh
conda activate ~/env_emp

# Installe OrthoFinder dans env_emp au premier lancement
if ! command -v orthofinder > /dev/null; then
    conda install -p ~/env_emp -c bioconda -c conda-forge orthofinder --yes
fi

ulimit -n 1000000 2> /dev/null || ulimit -n $(ulimit -Hn)    # beaucoup de fichiers ouverts
mkdir -p results

orthofinder -t $SLURM_CPUS_PER_TASK -M dendroblast -S diamond -1 -X \
    -o results/orthofinder -f data/proteomes

# Un FASTA par orthogroupe en copie unique, pour l'étape 2a
python3 scripts/single_copy_fasta.py results/orthofinder/Results_*/Orthogroups/Orthogroups.tsv \
    data/proteomes data/single_copy

echo "=== Terminé"
cat results/orthofinder/Results_*/Comparative_Genomics_Statistics/Statistics_Overall.tsv | head -n 20
