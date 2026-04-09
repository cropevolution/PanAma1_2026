#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/ntsynt-viz.txt
#SBATCH -e runs/panama1/logs/ntsynt-viz.err
#SBATCH -t 00:30:00
#SBATCH -J panama1_ntsynt-viz
#SBATCH --cpus-per-task=1
#SBATCH --mem=5gb
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

#############################

# Load necessary modules
module load lang/Miniconda3/23.9.0-0

conda activate /scratch/eludwig2/micromamba/envs/ntsynt-viz-env

# Define variables
BASE_DIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
OUTDIR="${BASE_DIR}/runs/panama1/synteny"
PREFIX="panama1_cor"
BLOCKS="${OUTDIR}/${PREFIX}.synteny_blocks.tsv"
FAI="${OUTDIR}/fais_cor.tsv"
NAMES="${OUTDIR}/${PREFIX}.name-conversions_cor.tsv"

cd ${OUTDIR}

# Run ntSynt
ntsynt_viz.py \
	--blocks ${BLOCKS} \
	--fais ${FAI} \
	--prefix ${PREFIX} \
	--name_conversion ${NAMES} \
	--target-genome A._hybridus \
	--ribbon_adjust 0.2 \
	--normalize \
	--format pdf \
	--height 40 \
	--width 60


