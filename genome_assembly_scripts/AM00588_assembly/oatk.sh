#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/AM00588_assembly/logs/oatk.out
#SBATCH -e runs/AM00588_assembly/logs/oatk.err
#SBATCH -t 04:00:00
#SBATCH -J oatk_AM00588
#SBATCH --cpus-per-task=24
#SBATCH --mem=50G

# Load necessary modules
module load bio/HMMER/3.4-gompi-2023a

source ~/.bashrc

# Define variables
ACCESSION="AM00588"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
READS="${BASEDIR}/${ACCESSION}_assembly/bam2fastq/${ACCESSION}_hifi.fastq.gz"
OUTDIR="${BASEDIR}/${ACCESSION}_assembly/organelles"
TMPDIR="/scratch/eludwig2/oatk/${ACCESSION}"
MITO="/home/eludwig2/tools/oatk-db/embryophyta_mito.fam"
CHLORO="/home/eludwig2/tools/oatk-db/embryophyta_pltd.fam"

mkdir -p ${OUTDIR} ${TMPDIR}

oatk \
	-o "${OUTDIR}/${ACCESSION}" \
	-t 24 \
	-k 1001 \
	-c 100 \
	-m ${MITO} \
	-p ${CHLORO} \
	-T ${TMPDIR} \
	-v 3 \
	${READS}
