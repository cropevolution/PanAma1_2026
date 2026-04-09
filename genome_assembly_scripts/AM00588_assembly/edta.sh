#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM00588_assembly/logs/edta.txt
#SBATCH -e runs/AM00588_assembly/logs/edta.err
#SBATCH -J edta_AM00588
#SBATCH -t 4-00:00:00
#SBATCH --cpus-per-task=38
#SBATCH --mem=150G

set -euo pipefail

##########################################

# Define variables
ACCESSION="AM00588"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
OUTDIR="${BASEDIR}/${ACCESSION}_assembly/annotate_repeats"
TMPDIR="/scratch/eludwig2/edta/${ACCESSION}"
ASSEMBLY_NAME="${ACCESSION}_corrected_man.fa"
ASSEMBLY="${BASEDIR}/${ACCESSION}_assembly/correct_assembly/${ASSEMBLY_NAME}"
REF_CDS="${TMPDIR}/Ahypochondriacus_v3.cds.fasta"
ANNOTATIONS="${OUTDIR}/${ASSEMBLY_NAME}.mod.EDTA.TEanno.out"
SOFTMASKED="${OUTDIR}/${ACCESSION}_softmasked.fa"
LAI_ASSEMBLY="${OUTDIR}/${ASSEMBLY_NAME}.mod"
LAI_INTACT="${OUTDIR}/${ASSEMBLY_NAME}.mod.pass.list"
LAI_ALL="${OUTDIR}/${ASSEMBLY_NAME}.mod.out"
LAI_OUTDIR="${BASEDIR}/${ACCESSION}_assembly/assess_assembly"
EDTA_SIF="/projects/sw/sif/EDTA-2.2.2-hdfd78af_1.sif"

# Create output directories if they don't exist
mkdir -p "${OUTDIR}"
mkdir -p "${TMPDIR}"

# Copy reference gene annotation to tmp directory
cp /projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.cds.fasta ${TMPDIR}/

# Change to tmp directory
cd "${TMPDIR}"

# Run EDTA inside Singularity with binding
export PYTHONNOUSERSITE=1
singularity exec \
        --bind /usr/bin/which \
        --bind "${BASEDIR}:${BASEDIR}" \
	--bind "${TMPDIR}:${TMPDIR}" \
        ${EDTA_SIF} /usr/local/share/EDTA/EDTA.pl \
        --genome ${ASSEMBLY} \
        --cds ${REF_CDS} \
        --step all \
        --sensitive 1 \
        --anno 1 \
        --threads 38 \
	--evaluate 1 \
        --overwrite 1

echo "Finished running EDTA at $(date)"

# Copy EDTA files
echo "Copying EDTA results to ${OUTDIR} ..."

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
    "${ASSEMBLY_NAME}.mod.EDTA.anno/${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat.redun.sum"
    "${ASSEMBLY_NAME}.mod.EDTA.anno/${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat.nested.sum"
    "${ASSEMBLY_NAME}.mod.EDTA.anno/${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat.all.sum"
    "${ASSEMBLY_NAME}.mod.EDTA.anno/${ASSEMBLY_NAME}.mod.EDTA.TE.fa.stat"
    "${ASSEMBLY_NAME}.mod.EDTA.anno/${ASSEMBLY_NAME}.mod.out"
    "${ASSEMBLY_NAME}.mod.EDTA.anno/${ASSEMBLY_NAME}.mod.EDTA.TEanno.out"
    "${ASSEMBLY_NAME}.mod.EDTA.raw/${ASSEMBLY_NAME}.mod.EDTA.intact.raw.fa"
    "${ASSEMBLY_NAME}.mod.EDTA.raw/${ASSEMBLY_NAME}.mod.EDTA.intact.raw.gff3"
    "${ASSEMBLY_NAME}.mod.EDTA.raw/LTR/${ASSEMBLY_NAME}.mod.pass.list"
)

for f in "${edta_files[@]}"; do
    if [ -f "${TMPDIR}/${f}" ]; then
        echo "Copying file: ${f}"
        cp "${TMPDIR}/${f}" "${OUTDIR}/"
    else
        echo "ERROR: Missing output file ${f}"
	exit 1
    fi
done

echo "Finished copying EDTA outputs to ${OUTDIR} at $(date)"

echo "Cleaning up LINE/RM_* directories in scratch to reduce file number"

LINE_DIR="${TMPDIR}/${ASSEMBLY_NAME}.mod.EDTA.raw/LINE"
if [[ -d "${LINE_DIR}" ]]; then
    echo "Removing RM_* directories in ${LINE_DIR}"
    find "${LINE_DIR}" -maxdepth 1 -type d -name "RM_*" -print -exec rm -rf {} +
    echo "RM_* directories removed at $(date)"
else
    echo "No LINE directory found, skipping cleanup"
fi

echo "==============================="
echo "Softmasking assembly"
echo "Genome: ${ASSEMBLY}"
echo "Input annotation file: ${ANNOTATIONS}"
echo "Output: ${SOFTMASKED}"

[[ -f "${ANNOTATIONS}" ]] || { echo "ERROR: Missing annotation file for masking"; exit 1; }

singularity exec \
    --bind /usr/bin/which \
    --bind "${BASEDIR}:${BASEDIR}" \
    ${EDTA_SIF} perl /usr/local/share/EDTA/bin/make_masked.pl \
    -genome ${ASSEMBLY} \
    -rmout ${ANNOTATIONS} \
    -minlen 1000 \
    -hardmask 0 \
    -threads 1

mv "${BASEDIR}/${ACCESSION}_assembly/correct_assembly/${ASSEMBLY_NAME}.new.masked" "${SOFTMASKED}"

echo "Finished make_masked.pl at $(date)"

echo "==============================="
echo "Calculating LAI"

cd ${LAI_OUTDIR}

# Check input file paths
echo "genome input: ${LAI_ASSEMBLY}"
echo "intact input: ${LAI_INTACT}"
echo "all input: ${LAI_ALL}"

[[ -f "${LAI_ASSEMBLY}" ]] || { echo "ERROR: Missing LAI genome"; exit 1; }
[[ -f "${LAI_INTACT}" ]] || { echo "ERROR: Missing LAI intact list"; exit 1; }
[[ -f "${LAI_ALL}" ]] || { echo "ERROR: Missing LAI annotation"; exit 1; }

singularity exec \
        --bind /usr/bin/which \
        --bind "${BASEDIR}:${BASEDIR}" \
        ${EDTA_SIF} /usr/local/bin/LAI \
        -genome ${LAI_ASSEMBLY} \
        -intact ${LAI_INTACT} \
        -all ${LAI_ALL} \
        -genome_size 500000000

echo "Finished calculating LAI at $(date)"
