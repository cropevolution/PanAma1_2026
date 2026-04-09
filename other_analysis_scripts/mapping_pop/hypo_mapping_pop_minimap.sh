#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/hypo_qtl_minimap.txt
#SBATCH -e runs/panama1/logs/hypo_qtl_minimap.err
#SBATCH -t 00:20:00
#SBATCH -J panama1_hypo_qtl_minimap
#SBATCH --cpus-per-task=24
#SBATCH --mem=64gb

#############################

# Load necessary modules
module load bio/minimap2/2.28-GCCcore-13.2.0 bio/SAMtools/1.19.2-GCC-13.2.0

# Define variables
REF="runs/syri/hypov3_chrom.fa"
OUTDIR="runs/panama1/hypo_mapping_pop/synteny"
ASSEMBLY="runs/AM01099_assembly/correct_assembly/AM01099_chrom.fa"
PAF="${OUTDIR}/AM01099_to_hypov3.paf"
BAM="${OUTDIR}/AM01099_to_hypov3.bam"

mkdir -p ${OUTDIR}

# Run minimap2
minimap2 -x asm5 -t 24 ${REF} ${ASSEMBLY} > ${PAF}

minimap2 -x asm5 -t 24 -a --eqx ${REF} ${ASSEMBLY} | \
    samtools sort -@ 24 -o ${BAM} -
samtools index ${BAM}

