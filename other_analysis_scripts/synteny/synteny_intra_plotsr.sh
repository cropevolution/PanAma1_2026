#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/plotsr.txt
#SBATCH -e runs/panama1/logs/plotsr.err
#SBATCH -t 00:15:00
#SBATCH -J plotsr_panama1
#SBATCH --mem 5g
#SBATCH --mail-type=ALL # if you want emails, otherwise remove
#SBATCH --mail-user=eludwig2@uni-koeln.de # receive an email with update

########################

# Activate plotsr environment
micromamba activate /scratch/eludwig2/micromamba/envs/syri-env

# Define variables
ACCESSION1="AM01113"
ACCESSION2="hypov3"
ACCESSION3="AM01080"
ACCESSION4="AM01297"
ACCESSION5="AM00588"
ACCESSION6="AM00359"
OUTDIR="runs/panama1/synteny/syri"

# Run plotsr to visualize syri results
plotsr \
        --sr "${OUTDIR}/${ACCESSION2}_to_${ACCESSION1}_syri.out" \
        --sr "${OUTDIR}/${ACCESSION3}_to_${ACCESSION2}_syri.out" \
        --sr "${OUTDIR}/${ACCESSION4}_to_${ACCESSION3}_syri.out" \
        --sr "${OUTDIR}/${ACCESSION5}_to_${ACCESSION4}_syri.out" \
        --sr "${OUTDIR}/${ACCESSION6}_to_${ACCESSION5}_syri.out" \
	--genomes "${OUTDIR}/genomes.txt" \
	--chrord "${OUTDIR}/chromosome.name.list.txt" \
	-o "${OUTDIR}/panama1_syri_plot.pdf" \
        -H 24 -W 16 -f 16

for i in {1..16}; do
	plotsr \
		--sr "${OUTDIR}/${ACCESSION2}_to_${ACCESSION1}_syri.out" \
		--sr "${OUTDIR}/${ACCESSION3}_to_${ACCESSION2}_syri.out" \
		--sr "${OUTDIR}/${ACCESSION4}_to_${ACCESSION3}_syri.out" \
		--sr "${OUTDIR}/${ACCESSION5}_to_${ACCESSION4}_syri.out" \
		--sr "${OUTDIR}/${ACCESSION6}_to_${ACCESSION5}_syri.out" \
		--genomes "${OUTDIR}/genomes.txt" \
		--chr chr_${i} \
		-o "${OUTDIR}/panama1_syri_plot_chr${i}.pdf" \
		-H 6 -W 12 -f 16
done
