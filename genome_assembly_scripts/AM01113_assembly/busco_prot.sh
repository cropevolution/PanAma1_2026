#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM01113_assembly/logs/busco_prot.txt
#SBATCH -e runs/AM01113_assembly/logs/busco_prot.err
#SBATCH -t 00:20:00
#SBATCH -J busco_prot_AM01113
#SBATCH --mem 10g
#SBATCH --cpus-per-task=16

########################

# Load necessary modules
module load bio/BUSCO/5.8.2-foss-2022b

# Define variables
ACCESSION="AM01113"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
TMPDIR="/scratch/eludwig2/busco"
OUTDIR="${BASEDIR}/runs/${ACCESSION}_assembly/assess_assembly/annotation/busco_prot"
DOWNLOADS="/scratch/eludwig2/busco/busco_downloads"
INPUT="${BASEDIR}/runs/${ACCESSION}_assembly/annotate_genes/${ACCESSION}_softmasked.filtered.prot.fa"
OUTPUT_NAME="${ACCESSION}_busco_prot"

mkdir -p ${TMPDIR} ${OUTDIR} ${BUSCO_DOWNLOADS}

cd ${TMPDIR}

# Run BUSCO
busco -i ${INPUT} -o "${ACCESSION}_prot" --out_path ${TMPDIR} --download_path ${DOWNLOADS} \
        -f -m proteins -l embryophyta_odb12 -c 16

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
