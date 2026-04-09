#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/assembly_stats_hypov3.txt
#SBATCH -e runs/panama1/logs/assembly_stats_hypov3.err
#SBATCH -t 00:10:00
#SBATCH -J hypov3_assembly_stats
#SBATCH --mem=5g
#SBATCH --mail-type=ALL # if you want emails, otherwise remove
#SBATCH --mail-user=eludwig2@uni-koeln.de # receive an email with update

########################

# Load necessary modules
module load bio/BBMap/39.01-GCC-12.2.0

# Define variables
ASSEMBLY="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
OUTDIR="runs/panama1/hypov3"

mkdir -p ${OUTDIR}

# Run stats.sh
stats.sh -Xmx4g \
	in=${ASSEMBLY} > "${OUTDIR}/assembly_stats_ragtag.txt"
