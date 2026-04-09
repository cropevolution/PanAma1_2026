#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/align_nlr_chr_%a.txt
#SBATCH -e runs/panama1/logs/align_nlr_chr_%a.err
#SBATCH -t 1:10:00
#SBATCH -J panama1_align_nlr
#SBATCH --cpus-per-task=12
#SBATCH --mem=24gb

#############################
# Load necessary modules
module load bio/minimap2/2.28-GCCcore-13.2.0

# Define variables
CHROM=$1  # chromosome number to analyze, provide when submitting script
ACCESSIONS=("AM01113" "hypov3" "AM01080" "AM01297" "AM00588" "AM00359")

OUTDIR="runs/panama1/nlrtracker/alignments/chr_${CHROM}"
FASTA_DIR="/scratch/eludwig2/nlr"
mkdir -p "${OUTDIR}"

# Make multi-FASTA for this chromosome
MULTIFA="${FASTA_DIR}/chr${CHROM}_multi.fa"
> "${MULTIFA}"  # empty file

for ACC in "${ACCESSIONS[@]}"; do
    FA="${FASTA_DIR}/${ACC}_chrom.prefixed.fa"
    # extract only the chromosome of interest
    awk -v chrom="${ACC}_chr_${CHROM}$" '
        BEGIN {RS=">"; ORS=""}
        NR>1 {
            header=$1
            sub(/\n/, "", header)
            if(header ~ chrom) {
                print ">"$0"\n"
            }
        }
    ' "${FA}" >> "${MULTIFA}"
done

echo "Multi-FASTA created: ${MULTIFA}"

# Run minimap2 all-vs-all within multi-fasta for chromosome
PAF="${OUTDIR}/chr_${CHROM}_all_vs_all.paf"

# preset: asm5 for moderate divergence; -c for full alignments; --eqx to output CIGAR for identity
minimap2 -x asm5 -c --eqx --secondary=yes -P -N 50 -t 12 "${MULTIFA}" "${MULTIFA}" > "${PAF}"

echo "Minimap2 PAF output: ${PAF}"
