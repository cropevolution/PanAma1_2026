#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/panama1/logs/svimasm_%A_%a.out
#SBATCH -e runs/panama1/logs/svimasm_%A_%a.err
#SBATCH -t 00:05:00
#SBATCH -J panama1_svimasm
#SBATCH --mem=1G
#SBATCH --array=0-5

#############################

# Load necessary modules
module load bio/BCFtools/1.19-GCC-13.2.0

micromamba activate /scratch/eludwig2/micromamba/envs/svimasm-env

# Arrays for accessions
ACCESSIONS=("Ahypov3" "AM01080" "AM01297" "AM00588" "AM00359" "AM01113")

# Define variables
REF="/projects/ag-stetter/reference_genomes/amaranthus_retroflexus/Amaranthus_retroflexus.v01_genomic_reverse_complemented.fa"
ACCESSION="${ACCESSIONS[$SLURM_ARRAY_TASK_ID]}"
BAM="runs/panama1/id_svs/retro/${ACCESSION}_to_retro.bam"
TMPDIR="/scratch/eludwig2/svim-asm/retro/${ACCESSION}"
OUTDIR="runs/panama1/id_svs/retro/svim-asm"

mkdir -p ${OUTDIR} ${TMPDIR}

svim-asm haploid \
	--min_sv_size 50 \
	${TMPDIR} \
	${BAM} \
	${REF}

bcftools sort "${TMPDIR}/variants.vcf" -o "${TMPDIR}/variants.sorted.vcf"
rm "${TMPDIR}/variants.vcf"
# Rename output files
for file in "${TMPDIR}"/*; do
    mv "$file" "${TMPDIR}/${ACCESSION}_$(basename "$file")"
done

# Move output files
mv ${TMPDIR}/* ${OUTDIR}
