#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM00359_assembly/logs/centier.txt
#SBATCH -e runs/AM00359_assembly/logs/centier.err
#SBATCH -t 4-00:00:00
#SBATCH -J centier_AM00359
#SBATCH --mem=200g
#SBATCH --mail-type=ALL # if you want emails, otherwise remove
#SBATCH --mail-user=eludwig2@uni-koeln.de # receive an email with update

########################

source ~/.bashrc

# Define variables
ACCESSION="AM00359"
TMPDIR="/scratch/eludwig2/centier/${ACCESSION}"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
OUTDIR="${BASEDIR}/runs/${ACCESSION}_assembly/chrom_features/centromere"
ASSEMBLY="${BASEDIR}/runs/${ACCESSION}_assembly/correct_assembly/${ACCESSION}_chrom.fa"
RENAMED_ASSEMBLY="${TMPDIR}/${ACCESSION}_chrom_renamed.fa"
GFF="runs/${ACCESSION}_assembly/annotate_genes/${ACCESSION}_softmasked.gff3"
RENAMED_GFF="${TMPDIR}/${ACCESSION}_softmasked.renamed.gff3"

# Create output directory if it doesn't exist
mkdir -p ${OUTDIR} ${TMPDIR}

# rename chromosome names to fit CentIER input requirements (remove _)
sed 's/^>chr_/>chr/' ${ASSEMBLY} > ${RENAMED_ASSEMBLY}
sed 's/^chr_/chr/' ${GFF} > ${RENAMED_GFF}

# Load conda environment
micromamba activate /scratch/eludwig2/micromamba/envs/centier-env

cd ${TMPDIR}

python3 /home/eludwig2/tools/CentIER/centIER.py \
	--gff ${RENAMED_GFF} \
	-o ${TMPDIR} \
	${RENAMED_ASSEMBLY}

BASENAME=$(basename "${RENAMED_ASSEMBLY}")

# Copy output files
echo "Copying CentIER results from ${TMPDIR} to ${OUTDIR} ..."

output_files=(
    "${BASENAME}_all_centromere_seq.txt"
    "${BASENAME}_all_centromere_seq.txt_l1.txt"
    "${BASENAME}_centromere_range.txt"
    "${BASENAME}_draw_cen.svg"
    "${BASENAME}LTR-hmmresult.txt"
    "${BASENAME}_LTR_positionb.txt"
    "${BASENAME}_ltr_position.txt"
    "${BASENAME}_ltr_position.txt_seqt.txt"
    "${BASENAME}_ltr_position.txt_seq.txt"
    "${BASENAME}_LTR_statistics.txt"
    "${BASENAME}_monomer_in_centromere.txt"
    "${BASENAME}_monomer_seq.txt"
)

for f in "${output_files[@]}"; do
    if [ -f "${TMPDIR}/${f}" ]; then
        echo "Copying file: ${f}"
        cp "${TMPDIR}/${f}" "${OUTDIR}/"
    else
        echo "WARNING: Missing file: ${f}"
    fi
done

echo "Finished copying CentIER outputs to ${OUTDIR} at $(date)"
