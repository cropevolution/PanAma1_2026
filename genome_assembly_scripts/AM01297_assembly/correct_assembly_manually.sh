#!/bin/bash -l
set -euo pipefail

module load bio/SAMtools/1.19.2-GCC-13.2.0

# USER INPUT
ACCESSION="AM01297"

# --- Correction 1 (flip END) ---
CHR1="chr_8"
FLIP_START1=25165006
#FLIP_END1 is end of chromosome (defined by CHR_LEN later)

# --- Correction 2 (flip BEGINNING) ---
CHR2="chr_13"
FLIP_END2=4337708
#FLIP_START2 is 1 (beginning of chr)

# PATHS
WORKDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs/${ACCESSION}_assembly"
OUTDIR="${WORKDIR}/correct_assembly"

ASSEMBLY="${OUTDIR}/${ACCESSION}_corrected.fa"
TMP_ASSEMBLY="${OUTDIR}/${ACCESSION}_tmp1.fa"
COR_ASSEMBLY="${OUTDIR}/${ACCESSION}_corrected_man.fa"

mkdir -p "${OUTDIR}"

# FUNCTIONS
fasta_to_single_line() {
    awk '/^>/ {if (NR>1) print ""; print $0; next} {printf "%s", $0} END {print ""}' "$1" > "$2"
}

rename_header() {
    awk -v chr="$2" 'BEGIN{printed=0} /^>/{if(!printed){print ">" chr; printed=1} next} {print}' "$1"
}

# CORRECTION 1
samtools faidx "${ASSEMBLY}"
FAI="${ASSEMBLY}.fai"

CHR_LEN=$(awk -v c="${CHR1}" '$1==c {print $2}' "${FAI}")
echo "${CHR1} length: ${CHR_LEN}"

if [[ -z "${CHR_LEN}" ]]; then
    echo "Chromosome ${CHR} not found in assembly"
    exit 1
fi

if (( FLIP_START >= CHR_LEN )); then
    echo "FLIP_START is beyond chromosome length"
    exit 1
fi

samtools faidx "${ASSEMBLY}" "${CHR1}:${FLIP_START1}-${CHR_LEN}" > "${OUTDIR}/region1.fa"
seqkit seq -r -p -t DNA "${OUTDIR}/region1.fa" > "${OUTDIR}/region1_flipped.fa"

samtools faidx "${ASSEMBLY}" "${CHR1}:1-$((FLIP_START1-1))" > "${OUTDIR}/chr1_tmp1.fa"

cat "${OUTDIR}/chr1_tmp1.fa" "${OUTDIR}/region1_flipped.fa" > "${OUTDIR}/chr1_tmp2.fa"

rename_header "${OUTDIR}/chr1_tmp2.fa" "${CHR1}" > "${OUTDIR}/chr1_tmp3.fa"
fasta_to_single_line "${OUTDIR}/chr1_tmp3.fa" "${OUTDIR}/chr1_corrected.fa"

# remove original chr1 and merge
awk -v chr="${CHR1}" '$1 != chr {print $1}' "${FAI}" | sort -u > "${OUTDIR}/other1.txt"
samtools faidx "${ASSEMBLY}" -r "${OUTDIR}/other1.txt" > "${OUTDIR}/others1.fa"

cat "${OUTDIR}/chr1_corrected.fa" "${OUTDIR}/others1.fa" > "${TMP_ASSEMBLY}"

# CORRECTION 2
samtools faidx "${TMP_ASSEMBLY}"
FAI="${TMP_ASSEMBLY}.fai"

CHR_LEN=$(awk -v c="${CHR2}" '$1==c {print $2}' "${FAI}")
echo "${CHR2} chromosome length: ${CHR_LEN}"

if [[ -z "${CHR_LEN}" ]]; then
    echo "Chromosome ${CHR} not found in assembly"
    exit 1
fi

if (( FLIP_END >= CHR_LEN )); then
    echo "FLIP_END is beyond chromosome length"
    exit 1
fi

samtools faidx "${TMP_ASSEMBLY}" "${CHR2}:1-${FLIP_END2}" > "${OUTDIR}/region2.fa"
seqkit seq -r -p -t DNA "${OUTDIR}/region2.fa" > "${OUTDIR}/region2_flipped.fa"

samtools faidx "${TMP_ASSEMBLY}" "${CHR2}:$((FLIP_END2+1))-${CHR_LEN}" > "${OUTDIR}/chr2_tmp1.fa"

cat "${OUTDIR}/region2_flipped.fa" "${OUTDIR}/chr2_tmp1.fa" > "${OUTDIR}/chr2_tmp2.fa"

rename_header "${OUTDIR}/chr2_tmp2.fa" "${CHR2}" > "${OUTDIR}/chr2_tmp3.fa"
fasta_to_single_line "${OUTDIR}/chr2_tmp3.fa" "${OUTDIR}/chr2_corrected.fa"

# remove original chr2 and merge
awk -v chr="${CHR2}" '$1 != chr {print $1}' "${FAI}" | sort -u > "${OUTDIR}/other2.txt"
samtools faidx "${TMP_ASSEMBLY}" -r "${OUTDIR}/other2.txt" > "${OUTDIR}/others2.fa"

cat "${OUTDIR}/chr2_corrected.fa" "${OUTDIR}/others2.fa" > "${COR_ASSEMBLY}"

samtools faidx "${COR_ASSEMBLY}"

# SORT ASSEMBLY

awk '
BEGIN {OFS="\t"}
{
    header = $0
    getline seq

    if (header ~ /^>chr_/) {
        type = 1
        name = header
        sub(/^>chr_/, "", name)
        num = name + 0
    } else if (header ~ /^>scaffold_/) {
        type = 2
        name = header
        sub(/^>scaffold_/, "", name)
        num = name + 0
    } else {
        type = 3
        num = 0
    }

    print type, num, $0, seq
}' "${COR_ASSEMBLY}" \
| sort -k1,1n -k2,2n \
| awk -F"\t" '{print $3; print $4}' \
> "${COR_ASSEMBLY}.sorted" && mv "${COR_ASSEMBLY}.sorted" "${COR_ASSEMBLY}"

# Extract chromosomes only
awk '/^>chr_/ {print; getline seq; print seq}' "${COR_ASSEMBLY}" > "${OUTDIR}/${ACCESSION}_chrom.fa"
# Extract non-chromosomes
awk '/^>chr_/ {getline; next} {print; getline seq; print seq}' "${COR_ASSEMBLY}" > "${OUTDIR}/${ACCESSION}_nonchrom.fa"

# CLEANUP
rm "${OUTDIR}/region1.fa" "${OUTDIR}/region1_flipped.fa" "${OUTDIR}/chr1_tmp1.fa" "${OUTDIR}/chr1_tmp2.fa" \
	"${OUTDIR}/chr1_tmp3.fa" "${OUTDIR}/chr1_corrected.fa" "${OUTDIR}/other1.txt" "${OUTDIR}/others1.fa" \
	"${TMP_ASSEMBLY}" "${TMP_ASSEMBLY}.fai" "${OUTDIR}/region2.fa" "${OUTDIR}/region2_flipped.fa" \
	"${OUTDIR}/chr2_tmp1.fa" "${OUTDIR}/chr2_tmp2.fa" "${OUTDIR}/chr2_tmp3.fa" "${OUTDIR}/chr2_corrected.fa" \
	"${OUTDIR}/other2.txt" "${OUTDIR}/others2.fa"


echo "Done: ${COR_ASSEMBLY}"
