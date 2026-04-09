#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/orthofinder_with_outgroup.txt
#SBATCH -e runs/panama1/logs/orthofinder_with_outgroup.err
#SBATCH -t 1:00:00
#SBATCH -J orthofinder_with_outgroup
#SBATCH --mem=12g
#SBATCH --cpus-per-task=32
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

########################

# Load necessary modules
module load bio/OrthoFinder/3.1.0-foss-2023a

# Set variables
OUTDIR="/scratch/eludwig2/orthofinder/with_outgroup"
mkdir -p ${OUTDIR}

# copy files to folder to run
cp runs/AM01080_assembly/annotate_genes/AM01080.filtered.prot.fa ${OUTDIR}/
cp runs/AM01113_assembly/annotate_genes/AM01113.filtered.prot.fa ${OUTDIR}/
cp runs/AM01297_assembly/annotate_genes/AM01297.filtered.prot.fa ${OUTDIR}/
cp runs/AM00588_assembly/annotate_genes/AM00588.filtered.prot.fa ${OUTDIR}/
cp runs/AM00359_assembly/annotate_genes/AM00359.filtered.prot.fa ${OUTDIR}/
cp /projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.prot.fasta ${OUTDIR}/Ahypochondriacus_v3.prot.fa
cp /projects/ag-stetter/reference_genomes/beta_vulgaris/BeetSet-2.genes.1408.pep.fa ${OUTDIR}/

# move into output directory
cd ${OUTDIR}

# remove transcript variants from files (keep longest)
for f in *fa ; do python /home/eludwig2/tools/orthofinder/primary_transcript.py $f ; done

# Run orthofinder
orthofinder -f "${OUTDIR}/primary_transcripts"

