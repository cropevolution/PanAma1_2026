#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/hypov3_busco_genome.txt
#SBATCH -e runs/panama1/logs/hypov3_busco_genome.err
#SBATCH -t 3:00:00
#SBATCH -J busco_genome_hypov3
#SBATCH --mem 64g
#SBATCH --ntasks=24
#SBATCH --mail-type=ALL # if you want emails, otherwise remove
#SBATCH --mail-user=eludwig2@uni-koeln.de # receive an email with update

########################

# Load necessary modules
module load bio/BUSCO/5.8.2-foss-2022b

# Define variables
ACCESSION="hypov3"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
INPUT="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
OUTDIR="${BASEDIR}/panama1/hypov3/busco_genome"
TMPDIR="/scratch/eludwig2/busco/"
DOWNLOADS="/scratch/eludwig2/busco/busco_downloads"

mkdir -p ${TMPDIR} ${OUTDIR} ${BUSCO_DOWNLOADS}

cd ${TMPDIR}

# Run BUSCO
busco -c 24 -i ${INPUT} -o "${ACCESSION}_genome" --out_path ${TMPDIR} --download_path ${DOWNLOADS} \
	-f -m genome -l embryophyta_odb12 --miniprot

echo "Copying BUSCO results to ${OUTDIR} ..."

# Copy files
files=(
	"full_table.tsv"
	"missing_busco_list.tsv"
	"short_summary.json"
	"short_summary.txt"
)

for f in "${files[@]}"; do
    if [ -f "${TMPDIR}/${ACCESSION}_genome/run_embryophyta_odb12/${f}" ]; then
        echo "Copying file: ${f}"
        cp "${TMPDIR}/${ACCESSION}_genome/run_embryophyta_odb12/${f}" "${OUTDIR}/"
    else
        echo "WARNING: Missing file: ${f}"
    fi
done
