#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/AM00359_assembly/logs/merqury.out
#SBATCH -e runs/AM00359_assembly/logs/merqury.err
#SBATCH -J merqury_AM00359
#SBATCH -t 01:00:00
#SBATCH --mem=64g
#SBATCH --cpus-per-task=24

###########################

# Define variables
ACCESSION="AM00359"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
READS="${BASEDIR}/${ACCESSION}_assembly/bam2fastq/${ACCESSION}_hifi.fastq.gz"
FASTA="${BASEDIR}/${ACCESSION}_assembly/correct_assembly/${ACCESSION}_corrected_man.fa"
OUTDIR="${BASEDIR}/${ACCESSION}_assembly/assess_assembly/merqury"

mkdir -p ${OUTDIR}

cd ${OUTDIR}

# Make meryl k-mer database
/home/eludwig2/tools/meryl-1.4.1/bin/meryl count k=20 output reads.meryl ${READS}
/home/eludwig2/tools/meryl-1.4.1/bin/meryl histogram reads.meryl > reads.meryl.hist

# Run merqury
/home/eludwig2/tools/merqury/merqury.sh reads.meryl ${FASTA} merqury
