#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/nlrtracker_hypov3.txt
#SBATCH -e runs/panama1/logs/nlrtracker_hypov3.err
#SBATCH -t 04:00:00
#SBATCH -J panama1_nlrtracker_hypov3
#SBATCH --cpus-per-task=32
#SBATCH --mem=32gb
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

#############################

# Load necessary modules
module load bio/InterProScan/5.73-104.0-GCC-13.3.0 bio/InterProScan_data/5.73-104.0-foss-2024a bio/HMMER/3.4-gompi-2024a lang/R/4.4.2-gfbf-2024a

# Define variables
ACCESSION="hypov3"
BASE_DIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
PROT_FASTA="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.prot.fasta"
OUTDIR="${BASE_DIR}/runs/panama1/nlrtracker/${ACCESSION}"

mkdir -p ${OUTDIR}
cd ${OUTDIR}

source ~/.bashrc

export R_LIBS_USER=/home/eludwig2/R/x86_64-pc-linux-gnu-library/4.4

# Run NLRtracker
/home/eludwig2/tools/NLRtracker/NLRtracker.sh \
	-s ${PROT_FASTA} \
	-o ${OUTDIR} \
	-c 32 \
        -i "${OUTDIR}/interpro_result.gff"
        -f "${OUTDIR}/fimo_out/fimo.gff"
