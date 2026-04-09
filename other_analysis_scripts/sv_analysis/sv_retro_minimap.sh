#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/sv_minimap_%A_%a.txt
#SBATCH -e runs/panama1/logs/sv_minimap_%A_%a.err
#SBATCH -t 00:20:00
#SBATCH -J panama1_sv_minimap
#SBATCH --cpus-per-task=12
#SBATCH --mem=50gb
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH --array=0-5

#############################

# Load necessary modules
module load bio/minimap2/2.28-GCCcore-13.2.0
module load bio/SAMtools/1.19.2-GCC-13.2.0

# Arrays for accessions and assemblies
ACCESSIONS=("Ahypov3" "AM01080" "AM01297" "AM00588" "AM00359" "AM01113")

ASSEMBLIES=(
	"/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
	"runs/AM01080_assembly/annotate_repeats/AM01080_softmasked.fa"
	"runs/AM01297_assembly/annotate_repeats/AM01297_softmasked.fa"
	"runs/AM00588_assembly/annotate_repeats/AM00588_softmasked.fa"
	"runs/AM00359_assembly/annotate_repeats/AM00359_softmasked.fa"
	"runs/AM01113_assembly/annotate_repeats/AM01113_softmasked.fa")

# Define variables
REF="/projects/ag-stetter/reference_genomes/amaranthus_retroflexus/Amaranthus_retroflexus.v01_genomic_reverse_complemented.fa"
OUTDIR="runs/panama1/id_svs/retro"
ACCESSION="${ACCESSIONS[$SLURM_ARRAY_TASK_ID]}"
ASSEMBLY="${ASSEMBLIES[$SLURM_ARRAY_TASK_ID]}"
OUTBAM="${OUTDIR}/${ACCESSION}_to_retro.bam"
OUTPAF="${OUTDIR}/${ACCESSION}_to_retro.paf"

mkdir -p ${OUTDIR}

# Run minimap2
minimap2 -x asm20 -t 12 ${REF} ${ASSEMBLY} > ${OUTPAF}
#minimap2 -x asm20 -t 12 -a --eqx ${REF} ${ASSEMBLY} | \
#    samtools sort -@ 12 -o ${OUTBAM} -
#samtools index ${OUTBAM}

