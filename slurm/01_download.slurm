#!/bin/bash
#SBATCH --job-name=dl_especes
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=02:00:00

# Télécharge les protéines et le GFF de chaque espèce de config/especes.tsv
# Lancement depuis la racine du projet : sbatch slurm/01_download.slurm

# 1. Charger conda (comme en TP) et l'environnement du projet
. /local/env/envconda.sh
if [ ! -d ~/env_emp ]; then
    conda create -p ~/env_emp -c conda-forge ncbi-datasets-cli unzip --yes
fi
conda activate ~/env_emp

# 2. Dossiers de sortie
mkdir -p data/raw data/proteomes_raw data/gff

# 3. Téléchargement, espèce par espèce
tail -n +2 config/especes.tsv | cut -f1 | while read -r espece; do
    id=$(echo "$espece" | tr ' ' '_')          # Zootoca vivipara -> Zootoca_vivipara
    echo "=== $id"

    datasets download genome taxon "$espece" --reference --include protein,gff3 \
        --filename data/raw/$id.zip < /dev/null
    unzip -o -q data/raw/$id.zip -d data/raw/$id

    cp $(find data/raw/$id -name protein.faa | head -n 1) data/proteomes_raw/$id.faa
    cp $(find data/raw/$id -name genomic.gff | head -n 1) data/gff/$id.gff

    echo "$id : $(grep -c '>' data/proteomes_raw/$id.faa) protéines"
done

echo "=== Terminé"
ls -lh data/proteomes_raw
