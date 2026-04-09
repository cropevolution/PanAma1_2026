#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM00588_assembly/logs/nanoqc.txt
#SBATCH -e runs/AM00588_assembly/logs/nanoqc.err
#SBATCH -t 6:00:00
#SBATCH -J nanoqc_AM00588
#SBATCH --mem=16g

#########################


# Activate the conda environment
micromamba activate /scratch/eludwig2/micromamba/envs/nanopack-env

# Define variables
ACCESSION="AM00588"
FASTQ_INPUT="runs/${ACCESSION}_assembly/bam2fastq/${ACCESSION}_hifi.fastq.gz"
OUTPUT_DIR="runs/${ACCESSION}_assembly/reads_qc/nanoqc_report"

# Create the directory if it doesn't exist
mkdir -p ${OUTPUT_DIR}

# Run nanoQC
nanoQC -o ${OUTPUT_DIR} ${FASTQ_INPUT}










