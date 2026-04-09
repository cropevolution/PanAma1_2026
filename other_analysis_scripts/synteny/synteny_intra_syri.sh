#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/syri_%A_%a.txt
#SBATCH -e runs/panama1/logs/syri_%A_%a.err
#SBATCH -t 1:10:00
#SBATCH -J syri_panama1
#SBATCH --cpus-per-task=12
#SBATCH --mem=24gb
#SBATCH --array=1-5
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

#############################
# Load necessary modules
module load bio/minimap2/2.28-GCCcore-13.2.0

# Activate SyRI environment
micromamba activate /scratch/eludwig2/micromamba/envs/syri-env

# Define output directory
OUTDIR="runs/panama1/synteny/syri"

mkdir -p "${OUTDIR}"

# Arrays for accessions and assemblies
ACCESSIONS=("AM01113" "hypov3" "AM01080" "AM01297" "AM00588" "AM00359")
ASSEMBLIES=(
    "runs/AM01113_assembly/correct_assembly/AM01113_chrom.fa"
    "runs/panama1/hypov3/hypov3_chrom.fa"
    "runs/AM01080_assembly/correct_assembly/AM01080_chrom.fa"
    "runs/AM01297_assembly/correct_assembly/AM01297_chrom.fa"
    "runs/AM00588_assembly/correct_assembly/AM00588_chrom.fa"
    "runs/AM00359_assembly/correct_assembly/AM00359_chrom.fa"
)

# Index handling
IDX="${SLURM_ARRAY_TASK_ID}"
PREV_IDX=$((IDX - 1))

ACCESSION="${ACCESSIONS[$IDX]}"
PREV_ACCESSION="${ACCESSIONS[$PREV_IDX]}"
ASSEMBLY="${ASSEMBLIES[$IDX]}"
PREV_ASSEMBLY="${ASSEMBLIES[$PREV_IDX]}"
SAM_FILE="${OUTDIR}/${ACCESSION}_to_${PREV_ACCESSION}.sam"

# Run minimap2
minimap2 -x asm5 -t 12 -a --eqx "${PREV_ASSEMBLY}" "${ASSEMBLY}" > "${SAM_FILE}"

# Run SyRI
syri \
    -c "${SAM_FILE}" \
    --dir "${OUTDIR}" \
    -r "${PREV_ASSEMBLY}" \
    -q "${ASSEMBLY}" \
    -F S \
    --prefix "${ACCESSION}_to_${PREV_ACCESSION}_"
