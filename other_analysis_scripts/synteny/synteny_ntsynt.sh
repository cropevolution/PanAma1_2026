#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/ntsynt.txt
#SBATCH -e runs/panama1/logs/ntsynt.err
#SBATCH -t 00:30:00
#SBATCH -J panama1_ntsynt
#SBATCH --cpus-per-task=48
#SBATCH --mem=10gb
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

#############################

# Load necessary modules
module load lang/Miniconda3/23.9.0-0

conda activate /projects/sw/ce/ntsynt/1.0.4

# Define variables
BASE_DIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
#ASSEMBLY1="${BASE_DIR}/runs/AM01113_assembly/annotate_repeats/AM01113.ragtag.scaffold.softmasked.fa"
ASSEMBLY2="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
#ASSEMBLY3="${BASE_DIR}/runs/AM01080_assembly/annotate_repeats/AM01080.ragtag.scaffold.softmasked.fa"
#ASSEMBLY4="${BASE_DIR}/runs/AM01297_assembly/annotate_repeats/AM01297.ragtag.scaffold.softmasked.fa"
#ASSEMBLY5="${BASE_DIR}/runs/AM00588_assembly/annotate_repeats/AM00588.ragtag.scaffold.softmasked.fa"
#ASSEMBLY6="${BASE_DIR}/runs/AM00359_assembly/annotate_repeats/AM00359.ragtag.scaffold.softmasked.fa"
ASSEMBLY1="${BASE_DIR}/runs/AM01113_assembly/correct_assembly/AM01113_corrected_man.fa"
ASSEMBLY3="${BASE_DIR}/runs/AM01080_assembly/correct_assembly/AM01080_corrected_man.fa"
ASSEMBLY4="${BASE_DIR}/runs/AM01297_assembly/correct_assembly/AM01297_corrected_man.fa"
ASSEMBLY5="${BASE_DIR}/runs/AM00588_assembly/correct_assembly/AM00588_corrected_man.fa"
ASSEMBLY6="${BASE_DIR}/runs/AM00359_assembly/correct_assembly/AM00359_corrected_man.fa"

OUTDIR="runs/panama1/synteny"

mkdir -p ${OUTDIR}
cd ${OUTDIR}

# Run ntSynt
ntSynt -d 5 -p panama1_cor -t 48 ${ASSEMBLY1} ${ASSEMBLY2} ${ASSEMBLY3} ${ASSEMBLY4} ${ASSEMBLY5} ${ASSEMBLY6}

