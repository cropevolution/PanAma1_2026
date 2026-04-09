#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/panama1/logs/database_diamond_%A_%a.out
#SBATCH -e runs/panama1/logs/database_diamond_%A_%a.err
#SBATCH -J diamonddb_panama1
#SBATCH -t 00:05:00
#SBATCH --mem=50g
#SBATCH --cpus-per-task=24
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH --array=0-5

###########################

# Load necessary modules
module load bio/DIAMOND/2.1.8-GCC-12.3.0

# Define paths
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
ACCESSIONS=("AM01113" "hypov3" "AM01080" "AM01297" "AM00588" "AM00359")

# Define variables
ACCESSION="${ACCESSIONS[$SLURM_ARRAY_TASK_ID]}"
FASTA="${BASEDIR}/runs/panama1/synteny/mcscanx/${ACCESSION}.chrom.prot.fa"
SCRATCH_DB_DIR="/scratch/eludwig2/mcscanx/diamond/${ACCESSION}_db"

mkdir -p ${SCRATCH_DB_DIR}

cd ${SCRATCH_DB_DIR}

# Make Diamond database
diamond makedb \
	--in ${FASTA} \
	-d ${ACCESSION}

