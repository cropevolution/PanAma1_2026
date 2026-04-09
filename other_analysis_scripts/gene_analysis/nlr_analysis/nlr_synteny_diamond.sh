#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/align_nlr_diamond.txt
#SBATCH -e runs/panama1/logs/align_nlr_diamond.err
#SBATCH -t 1:10:00
#SBATCH -J panama1_align_nlr_diamond
#SBATCH --cpus-per-task=12
#SBATCH --mem=24gb

#############################
# Load necessary modules
module load bio/minimap2/2.28-GCCcore-13.2.0

OUTDIR="runs/panama1/nlrtracker/diamond"
FASTA_DIR="/scratch/eludwig2/nlr"
mkdir -p "${OUTDIR}"

# previously ran
# cat runs/AM01113_assembly/annotate_genes/AM01113.filtered.prot.fa /projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.prot.fasta runs/AM01080_assembly/annotate_genes/AM01080.filtered.prot.fa runs/AM01297_assembly/annotate_genes/AM01297.filtered.prot.fa runs/AM00588_assembly/annotate_genes/AM00588.filtered.prot.fa runs/AM00359_assembly/annotate_genes/AM00359.filtered.prot.fa > /scratch/eludwig2/nlr/all_prot.fa
# module load bio/DIAMOND/2.1.11-GCC-13.3.0
# diamond makedb --in /scratch/eludwig2/nlr/all_prot.fa -d /scratch/eludwig2/nlr/all_prot

diamond blastp \
  -d all_prot \
  -q all_prot.fa \
  -o diamond_all_vs_all.tsv \
  --very-sensitive \
  -k 50 \
  -e 1e-5 \
  --threads 12 \
  --outfmt 6
