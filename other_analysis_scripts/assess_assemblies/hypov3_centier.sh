#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/hypov3_centier.txt
#SBATCH -e runs/panama1/logs/hypov3_centier.err
#SBATCH -t 2-00:00:00
#SBATCH -J centier_hypov3
#SBATCH --mem=80g
#SBATCH --mail-type=ALL # if you want emails, otherwise remove
#SBATCH --mail-user=eludwig2@uni-koeln.de # receive an email with update

########################

source ~/.bashrc

# Define variables
ACCESSION="hypov3"
TMPDIR="/scratch/eludwig2/centier/${ACCESSION}"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
OUTDIR="${BASEDIR}/runs/panama1/hypov3/chrom_features/centromere"
ASSEMBLY="${BASEDIR}/runs/panama1/hypov3/hypov3_chrom.fa"
RENAMED_ASSEMBLY="${TMPDIR}/${ACCESSION}_chrom_renamed.fa"
GFF="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.gff"
RENAMED_GFF="${TMPDIR}/${ACCESSION}.renamed.gff3"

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

mv "${TMPDIR}/${BASENAME}_all_centromere_seq.txt" "${OUTDIR}/${BASENAME}_all_centromere_seq.txt"
mv "${TMPDIR}/${BASENAME}_all_centromere_seq.txt_l1.txt" "${OUTDIR}/${BASENAME}_all_centromere_seq.txt_l1.txt"
mv "${TMPDIR}/${BASENAME}_centromere_range.txt" "${OUTDIR}/${BASENAME}_centromere_range.txt"
mv "${TMPDIR}/${BASENAME}_draw_cen.svg" "${OUTDIR}/${BASENAME}_draw_cen.svg"
mv "${TMPDIR}/${BASENAME}LTR-hmmresult.txt" "${OUTDIR}/${BASENAME}LTR-hmmresult.txt"
mv "${TMPDIR}/${BASENAME}_LTR_positionb.txt" "${OUTDIR}/${BASENAME}_LTR_positionb.txt"
mv "${TMPDIR}/${BASENAME}_ltr_position.txt" "${OUTDIR}/${BASENAME}_ltr_position.txt"
mv "${TMPDIR}/${BASENAME}_ltr_position.txt_seqt.txt" "${OUTDIR}/${BASENAME}_ltr_position.txt_seqt.txt"
mv "${TMPDIR}/${BASENAME}_ltr_position.txt_seq.txt" "${OUTDIR}/${BASENAME}_ltr_position.txt_seq.txt"
mv "${TMPDIR}/${BASENAME}_LTR_statistics.txt" "${OUTDIR}/${BASENAME}_LTR_statistics.txt"
mv "${TMPDIR}/${BASENAME}_monomer_in_centromere.txt" "${OUTDIR}/${BASENAME}_monomer_in_centromere.txt"
mv "${TMPDIR}/${BASENAME}_monomer_seq.txt" "${OUTDIR}/${BASENAME}_monomer_seq.txt"

