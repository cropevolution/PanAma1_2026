#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/[ACCESSSION]_assembly/logs/tidk_initial.out
#SBATCH -e runs/AM01113_assembly/logs/tidk_initial.err
#SBATCH -t 00:10:00
#SBATCH -J tidk_initial_AM01113
#SBATCH --mem 5g

########################

# Activate environment for tidk
micromamba activate /scratch/eludwig2/micromamba/envs/tidk-env

# Set working directory to root directory of ARC
cd /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/ || exit

# Define variables
ACCESSION="AM01113"
TELO_OUTDIR="runs/${ACCESSION}_assembly/correct_assembly/chrom_features/telomeres"
CONTIG_OUTDIR="runs/${ACCESSION}_assembly/correct_assembly/chrom_features/contig_breaks"
ASSEMBLY="runs/${ACCESSION}_assembly/correct_assembly/${ACCESSION}_corrected.fa"

mkdir -p ${TELO_OUTDIR} ${CONTIG_OUTDIR}

# Run tidk to search for telomeric repeats, get both tsv and bedgraph outputs
tidk search -s AAACCCT -w 1000 --log -e tsv -o "tidk_telo_${ACCESSION}" -d ${TELO_OUTDIR} ${ASSEMBLY}
tidk search -s AAACCCT -w 1000 --log -e bedgraph -o "tidk_telo_${ACCESSION}" -d ${TELO_OUTDIR} ${ASSEMBLY}

# Plot tidk results
tidk plot -t "${TELO_OUTDIR}/tidk_telo_${ACCESSION}_telomeric_repeat_windows.tsv" \
	-o "${TELO_OUTDIR}/tidk_telo_plot_${ACCESSION}"


# Run tidk to search for Ns (contig borders), get both tsv and bedgraph outputs
tidk search -s N -w 1000 --log -e tsv -o "tidk_contig_${ACCESSION}" -d ${CONTIG_OUTDIR} ${ASSEMBLY}
tidk search -s N -w 1000 --log -e bedgraph -o "tidk_contig_${ACCESSION}" -d ${CONTIG_OUTDIR} ${ASSEMBLY}

# Plot tidk results
tidk plot -t "${CONTIG_OUTDIR}/tidk_contig_${ACCESSION}_telomeric_repeat_windows.tsv" \
        -o "${CONTIG_OUTDIR}/tidk_contig_plot_${ACCESSION}"
