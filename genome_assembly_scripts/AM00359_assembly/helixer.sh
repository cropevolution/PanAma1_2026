#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM00359_assembly/logs/helixer.txt
#SBATCH -e runs/AM00359_assembly/logs/helixer.err
#SBATCH -J helixer_AM00359
#SBATCH -t 2:00:00
#SBATCH -p gpu
#SBATCH -G h100:1
#SBATCH -c 8
#SBATCH --mem=16G

set -euo pipefail

##########################################

# Define variables
ACCESSION="AM00359"
SPECIESID="Aqui_PI490466"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
ASSEMBLY="${BASEDIR}/runs/${ACCESSION}_assembly/annotate_repeats/${ACCESSION}_softmasked.fa"
TMPFILE="${ACCESSION}_helixernames_unfiltered.genes.gff3"
OUTFILE="${ACCESSION}_unfiltered.genes.gff3"
TMPDIR="/scratch/eludwig2/helixer/${ACCESSION}"
OUTDIR="${BASEDIR}/runs/${ACCESSION}_assembly/annotate_genes"
HELIXER_SIF="/projects/sw/sif/helixer-docker_helixer_v0.3.4_cuda_12.2.2-cudnn8.sif"

# Create output directory
mkdir -p ${OUTDIR} ${TMPDIR}

# Make output directory the working directory
cd ${TMPDIR}

unset PYTHONPATH
unset PYTHONHOME
export PYTHONNOUSERSITE=1

singularity run --nv \
	--bind "${TMPDIR}:${TMPDIR}" \
	--bind "${BASEDIR}:${BASEDIR}" \
	${HELIXER_SIF} Helixer.py \
	--fasta-path ${ASSEMBLY} \
	--lineage land_plant \
	--species ${SPECIESID} \
	--gff-output-path "${TMPDIR}/${TMPFILE}"

# Rename Helixer gene IDs
perl -pe 's/_chr_(\d+)_([0-9]+)/_chr$1g$2/g' \
    "${TMPDIR}/${TMPFILE}" > "${TMPDIR}/${OUTFILE}"

# Move final file to output directory
mv "${TMPDIR}/${OUTFILE}" "${OUTDIR}/"

