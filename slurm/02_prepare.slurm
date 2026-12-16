#!/bin/bash
#SBATCH --job-name=prepare
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=01:00:00

# Étape 0 (suite) — Une protéine par gène + en-têtes renommés, avant OrthoFinder
# Entrée  : data/proteomes_raw/*.faa et data/gff/*.gff
# Sortie  : data/proteomes/Genre_espece.fa
# Lancement depuis la racine du projet : sbatch slurm/02_prepare.slurm

. /local/env/envconda.sh
conda activate ~/env_emp

mkdir -p data/proteomes

for faa in data/proteomes_raw/*.faa; do
    id=$(basename $faa .faa)                    # Zootoca_vivipara
    espece=$(echo $id | tr '_' '.')             # Zootoca.vivipara (comme l'Example_2)
    python3 scripts/longest_isoform.py $faa data/gff/$id.gff $espece data/proteomes/$id.fa
done

echo "=== Terminé"
grep -c '>' data/proteomes/*.fa
