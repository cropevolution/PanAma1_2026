#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/hypov3_edta_og.txt
#SBATCH -e runs/panama1/logs/hypov3_edta_og.err
#SBATCH -J edta_hypov3_og
#SBATCH -t 5-00:00:00
#SBATCH --cpus-per-task=64
#SBATCH --mem=250G
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

##########################################

# Define variables
ACCESSION="hypov3_og"
BASE_DIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
OUT_DIR="${BASE_DIR}/panama1/hypov3_edta_og"
TMP_DIR="/scratch/eludwig2/edta/${ACCESSION}"
SOFT_ASSEMBLY="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
ASSEMBLY="${OUT_DIR}/Ahypochondriacus_v3.fasta"
ASSEMBLY_NAME="Ahypochondriacus_v3.fasta"
REF_CDS="${BASE_DIR}/hypo_align_ross_ibarra/Ahypochondriacus_v3_cds.fa"
#"${BASE_DIR}/panama1/hypov3_edta/Ahypochondriacus_v3.cds.fasta"
#"${BASE_DIR}/hypo_align_ross_ibarra/Ahypochondriacus_v3_cds.fa"
#"/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.cds.fasta"
EDTA_SIF="/projects/sw/sif/EDTA-2.2.2-hdfd78af_1.sif"

# Create output directories if they don't exist
mkdir -p "${OUT_DIR}"
mkdir -p "${TMP_DIR}"

# Change to tmp directory
cd "${TMP_DIR}"

# capitalize input fasta
#awk 'BEGIN{FS=" "}{if(!/>/){print toupper($0)}else{print $1}}' ${SOFT_ASSEMBLY} > ${ASSEMBLY}

# Run EDTA inside Singularity with binding
#export PYTHONNOUSERSITE=1
#singularity exec \
#        --bind /usr/bin/which \
#        --bind "${BASE_DIR}:${BASE_DIR}" \
#        ${EDTA_SIF} /usr/local/share/EDTA/EDTA.pl \
#        --genome ${ASSEMBLY} \
#        --cds ${REF_CDS} \
#        --step all \
#        --sensitive 1 \
#        --anno 1 \
#        --threads 38 \
#	--evaluate 1 \
#        --overwrite 1

echo "Copying EDTA results to ${OUT_DIR} ..."

# Copy top-level EDTA files
edta_files=(
    "${ASSEMBLY_NAME}.mod.EDTA.TElib.fa"
    "${ASSEMBLY_NAME}.mod.EDTA.TEanno.gff3"
    "${ASSEMBLY_NAME}.mod.EDTA.TEanno.sum"
    "${ASSEMBLY_NAME}.mod.EDTA.TEanno.density_plots.pdf"
    "${ASSEMBLY_NAME}.mod_divergence_plot.pdf"
    "${ASSEMBLY_NAME}.mod.EDTA.intact.fa"
    "${ASSEMBLY_NAME}.mod.EDTA.intact.gff3"
    "${ASSEMBLY_NAME}.mod.MAKER.masked"
    "${ASSEMBLY_NAME}.mod"
)

for f in "${edta_files[@]}"; do
    if [ -f "${TMP_DIR}/${f}" ]; then
        echo "Copying file: ${f}"
        cp "${TMP_DIR}/${f}" "${OUT_DIR}/"
    else
        echo "WARNING: Missing file: ${f}"
    fi
done

# Copy files inside .mod.EDTA.anno subdir
anno_dir="${TMP_DIR}/${ASSEMBLY_NAME}.mod.EDTA.anno"

anno_files=(
    "${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat.redun.sum"
    "${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat.nested.sum"
    "${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat.all.sum"
    "${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat"
    "${ASSEMBLY_NAME}.mod.out"
)

for f in "${anno_files[@]}"; do
    if [ -f "${anno_dir}/${f}" ]; then
        echo "Copying annotation file: ${f}"
        cp "${anno_dir}/${f}" "${OUT_DIR}/"
    else
        echo "WARNING: Missing annotation file: ${f}"
    fi
done

# Copy files inside .mod.EDTA.raw subdir
raw_dir="${TMP_DIR}/${ASSEMBLY_NAME}.mod.EDTA.raw"

raw_files=(
    "${ASSEMBLY_NAME}.mod.EDTA.intact.raw.fa"
    "${ASSEMBLY_NAME}.mod.EDTA.intact.raw.gff3"
    "LTR/${ASSEMBLY_NAME}.mod.pass.list"
)

for f in "${raw_files[@]}"; do
    if [ -f "${raw_dir}/${f}" ]; then
        echo "Copying raw file: ${f}"
        cp "${raw_dir}/${f}" "${OUT_DIR}/"
    else
        echo "WARNING: Missing raw file: ${f}"
    fi
done

echo "Finished copying EDTA outputs to ${OUT_DIR}"
