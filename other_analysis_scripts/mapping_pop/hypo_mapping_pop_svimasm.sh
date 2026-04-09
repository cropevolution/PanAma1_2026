#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/panama1/logs/hypo_qtl_svimasm.out
#SBATCH -e runs/panama1/logs/hypo_qtl_svimasm.err
#SBATCH -t 00:05:00
#SBATCH -J panama1_hypo_qtl_svimasm
#SBATCH --mem=1G

#############################

# Load necessary modules
module load bio/BCFtools/1.19-GCC-13.2.0

micromamba activate /scratch/eludwig2/micromamba/envs/svimasm-env

# Define variables
REF="runs/syri/hypov3_chrom.fa"
OUTDIR="runs/panama1/hypo_mapping_pop/overlap_sv"
TMPDIR="/scratch/eludwig2/svim-asm/hypo_qtl"
BAM="runs/panama1/hypo_mapping_pop/synteny/AM01099_to_hypov3.bam"


mkdir -p ${TMPDIR}

svim-asm haploid \
	--min_sv_size 50 \
	${TMPDIR} \
	${BAM} \
	${REF}

bcftools sort "${TMPDIR}/variants.vcf" -o "${TMPDIR}/variants.sorted.vcf"
rm "${TMPDIR}/variants.vcf"
# Rename output files
for file in "${TMPDIR}"/*; do
    mv "$file" "${TMPDIR}/$(basename "$file")"
done

# Move output files
mv ${TMPDIR}/* ${OUTDIR}
