#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/panama1/logs/hypov3_merqury.out
#SBATCH -e runs/panama1/logs/hypov3_merqury.err
#SBATCH -J merqury_hypov3
#SBATCH -t 01:00:00
#SBATCH --mem=64g
#SBATCH --cpus-per-task=24
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

###########################

# Define paths
ACCESSION="hypov3"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
READS="/scratch/eludwig2/hypov3_data/ERR15156943.fastq"
FASTA="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
OUTDIR="${BASEDIR}/panama1/hypov3/merqury"

mkdir -p ${OUTDIR}

cd ${OUTDIR}

# Make meryl k-mer database
/home/eludwig2/tools/meryl-1.4.1/bin/meryl count k=20 output reads.meryl ${READS}
/home/eludwig2/tools/meryl-1.4.1/bin/meryl histogram reads.meryl > reads.meryl.hist

# Run merqury
/home/eludwig2/tools/merqury/merqury.sh reads.meryl ${FASTA} merqury
