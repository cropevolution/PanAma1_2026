#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM00359_assembly/logs/nanoplot.txt
#SBATCH -e runs/AM00359_assembly/logs/nanoplot.err
#SBATCH -t 2:00:00
#SBATCH -J nanoplot_AM00359
#SBATCH --ntasks=16
#SBATCH --mem=10g

#########################

# Activate the conda environment
micromamba activate /scratch/eludwig2/micromamba/envs/nanopack-env

# Define variables
ACCESSION="AM00359"
FASTQ_INPUT="runs/${ACCESSION}_assembly/bam2fastq/${ACCESSION}_hifi.fastq.gz"
OUTPUT_DIR="runs/${ACCESSION}_assembly/reads_qc/nanoplot_report"

# Create the directory if it doesn't exist
mkdir -p ${OUTPUT_DIR}

# Run NanoPlot
NanoPlot -o ${OUTPUT_DIR} -t 16 --huge --loglength --N50 \
	--plots kde --format pdf --fastq ${FASTQ_INPUT}











