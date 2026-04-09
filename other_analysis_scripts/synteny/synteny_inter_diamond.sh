#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/panama1/logs/diamond_%A_%a.out
#SBATCH -e runs/panama1/logs/diamond_%A_%a.err
#SBATCH -J diamond_panama1
#SBATCH -t 00:10:00
#SBATCH --mem=10g
#SBATCH --cpus-per-task=32
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH --array=0-4

###########################

# Load necessary modules
module load bio/DIAMOND/2.1.8-GCC-12.3.0

# Define paths
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
ACCESSIONS=("AM01113" "hypov3" "AM01080" "AM01297" "AM00588" "AM00359")

# Index handling
IDX="${SLURM_ARRAY_TASK_ID}"
NEXT_IDX=$((IDX + 1))

ACCESSION="${ACCESSIONS[$IDX]}"
NEXT_ACCESSION="${ACCESSIONS[$NEXT_IDX]}"
FASTA="${BASEDIR}/runs/panama1/synteny/mcscanx/${ACCESSION}.chrom.prot.fa"
SCRATCHDIR="/scratch/eludwig2/mcscanx/diamond"
OUTDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs/panama1/synteny/mcscanx"

mkdir -p ${OUTDIR} "${SCRATCHDIR}/tmp"

cd ${OUTDIR}

# DIAMOND blastx
diamond blastp \
	--db "${SCRATCHDIR}/${NEXT_ACCESSION}_db/${NEXT_ACCESSION}.dmnd" \
	--query "${FASTA}" \
	--out "${ACCESSION}_vs_${NEXT_ACCESSION}.blast" \
	--outfmt 6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore \
	--evalue 1e-10 \
	--max-target-seqs 5 \
	--threads 32 \
	--tmpdir "${SCRATCHDIR}/tmp" \
	--sensitive \
	--verbose

echo "Done: ${ACCESSION} vs ${NEXT_ACCESSION}"
