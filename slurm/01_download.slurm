#!/bin/bash
#SBATCH --job-name=dl_especes
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --time=02:00:00

# =============================================================================
# 01_download.slurm — Téléchargement des protéomes et annotations depuis NCBI
#
# Pour chaque espèce de config/especes.tsv :
#   1. cherche le génome annoté de référence (RefSeq de préférence) ;
#   2. télécharge les protéines (protein.faa) et l'annotation (GFF3) ;
#   3. note l'accession, le niveau d'assemblage et le BUSCO dans
#      config/especes_ncbi.tsv.
#
# Lancement, depuis la racine du projet :
#   mkdir -p logs && sbatch 01_download.slurm
# Si les nœuds de calcul n'ont pas accès à internet (le script le vérifie),
# lancer sur la frontale, c'est léger :
#   bash 01_download.slurm
#
# Relancer le script ne retélécharge pas les espèces déjà présentes.
# =============================================================================

set -euo pipefail

# --- Chemins -----------------------------------------------------------------
PROJET=${SLURM_SUBMIT_DIR:-$(pwd)}
cd "$PROJET"

ESPECES=config/especes.tsv          # colonne 1 = nom d'espèce, ligne 1 = en-tête
RESUME=config/especes_ncbi.tsv      # sortie : résumé NCBI par espèce
RAW=data/raw                        # archives zip de NCBI
PROTEOMES=data/proteomes_raw        # protein.faa renommés Genre_espece.faa
GFF=data/gff                        # annotations renommées Genre_espece.gff
ENV=~/env_viviparite                # environnement conda du projet

mkdir -p "$RAW" "$PROTEOMES" "$GFF" logs

echo "[LOG: Démarrage] Job=${SLURM_JOB_ID:-local} hôte=$(hostname) dossier=$PROJET"

# --- Conda : chargement et environnement (créé une seule fois) ----------------
. /local/env/envconda.sh

if [ ! -d "$ENV" ]; then
    echo "[LOG: Conda] Création de l'environnement $ENV"
    conda create -p "$ENV" -c conda-forge -c bioconda ncbi-datasets-cli jq unzip --yes
fi
conda activate "$ENV"
echo "[LOG: Conda] $(datasets --version)"

# --- Accès à NCBI depuis cette machine ? --------------------------------------
if ! curl -s --max-time 15 -o /dev/null https://api.ncbi.nlm.nih.gov/datasets/v2/version; then
    echo "[ERREUR] Pas d'accès à NCBI depuis $(hostname)."
    echo "         Relancer sur la frontale : bash 01_download.slurm"
    exit 1
fi

# --- Liste des espèces --------------------------------------------------------
mapfile -t LISTE < <(tail -n +2 "$ESPECES" | cut -f1 | sed '/^\s*$/d')
echo "[LOG: Espèces] ${#LISTE[@]} espèce(s) dans $ESPECES"

echo -e "espece\tid\taccession\tniveau_assemblage\tbusco_complet_pct\tlignee_busco\tgenes_proteines\tnb_proteines" > "$RESUME"

# --- Choix de l'accession : référence annotée, RefSeq (GCF) avant GenBank (GCA)
choisir_accession () {
    local sp="$1" options="$2"
    datasets summary genome taxon "$sp" --annotated $options --as-json-lines 2>/dev/null </dev/null \
        | jq -rs 'map(select(.accession | startswith("GCF"))) + map(select(.accession | startswith("GCA")))
                  | .[0] // empty | .accession'
}

# --- Boucle principale --------------------------------------------------------
for sp in "${LISTE[@]}"; do
    id=${sp// /_}                    # "Zootoca vivipara" -> Zootoca_vivipara

    acc=$(choisir_accession "$sp" "--reference")
    if [ -z "$acc" ]; then
        echo "[LOG: $id] Pas de génome de référence annoté, recherche sans --reference"
        acc=$(choisir_accession "$sp" "")
    fi
    if [ -z "$acc" ]; then
        echo "[ATTENTION: $id] Aucun génome annoté sur NCBI -> espèce à remplacer"
        echo -e "$sp\t$id\tABSENT" >> "$RESUME"
        continue
    fi

    # Téléchargement (sauté si déjà fait)
    if [ -s "$PROTEOMES/$id.faa" ] && [ -s "$GFF/$id.gff" ]; then
        echo "[LOG: $id] Déjà téléchargé ($acc), rien à faire"
    else
        echo "[LOG: $id] Téléchargement de $acc"
        datasets download genome accession "$acc" --include protein,gff3 \
            --filename "$RAW/$id.zip" </dev/null
        rm -rf "$RAW/$id"
        unzip -o -q "$RAW/$id.zip" -d "$RAW/$id"

        faa=$(find "$RAW/$id" -name "protein.faa" | head -n 1)
        gff=$(find "$RAW/$id" -name "genomic.gff" | head -n 1)
        if [ -z "$faa" ] || [ -z "$gff" ]; then
            echo "[ATTENTION: $id] protein.faa ou genomic.gff absent de l'archive"
            echo -e "$sp\t$id\t$acc\tFICHIERS_MANQUANTS" >> "$RESUME"
            continue
        fi
        cp "$faa" "$PROTEOMES/$id.faa"
        cp "$gff" "$GFF/$id.gff"
    fi

    # Résumé NCBI de l'assemblage choisi
    nprot=$(grep -c '^>' "$PROTEOMES/$id.faa")
    datasets summary genome accession "$acc" --as-json-lines </dev/null \
        | jq -r --arg sp "$sp" --arg id "$id" --arg n "$nprot" '[
            $sp, $id, .accession,
            .assembly_info.assembly_level,
            ((.annotation_info.busco.complete // 0) * 1000 | round / 10),
            (.annotation_info.busco.busco_lineage // "NA"),
            (.annotation_info.stats.gene_counts.protein_coding // "NA"),
            $n
          ] | @tsv' >> "$RESUME"

    echo "[LOG: $id] OK : $nprot protéines (isoformes comprises)"
done

# --- Bilan --------------------------------------------------------------------
echo "[LOG: Terminé] Résumé dans $RESUME :"
cat "$RESUME"
n_pb=$(grep -cE 'ABSENT|FICHIERS_MANQUANTS' "$RESUME" || true)
[ "$n_pb" -gt 0 ] && echo "[ATTENTION] $n_pb espèce(s) à remplacer ou à vérifier (voir ci-dessus)"
exit 0
