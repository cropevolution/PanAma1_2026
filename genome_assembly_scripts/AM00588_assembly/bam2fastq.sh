#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM00588_assembly/logs/bam2fastq.txt
#SBATCH -e runs/AM00588_assembly/logs/bam2fastq.err
#SBATCH -t 2:00:00
#SBATCH -J bam2fastq_AM00588
#SBATCH --mem 1g

#############################

# activate environment
micromamba activate /scratch/eludwig2/micromamba/envs/pbtk-env

# Define variables
ACCESSION="AM00588"
BAM_INPUT="/projects/ag-stetter/eludwig2/data/AM00588/AM00588_a/AM00588_a_m64164_220414_221906.hifi.bam"
OUTPUT_DIR="runs/${ACCESSION}_assembly/bam2fastq"

# Create the directory if it doesn't exist
mkdir -p ${OUTPUT_DIR}

# Run bam2fastq
bam2fastq -o "${OUTPUT_DIR}/${ACCESSION}_hifi" ${BAM_INPUT}
