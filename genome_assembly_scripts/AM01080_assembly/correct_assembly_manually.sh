#!/bin/bash -l
set -euo pipefail

module load bio/SAMtools/1.19.2-GCC-13.2.0

# USER INPUT ONLY SECTION
ACCESSION="AM01080"
CHR="chr_13"
FLIP_END=3327066
#FLIP_START doesn't need to be defined, is always 1 (beginning of chr)

# PATHS
WORKDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs/${ACCESSION}_assembly"
OUTDIR="${WORKDIR}/correct_assembly"
ASSEMBLY="${OUTDIR}/${ACCESSION}_corrected.fa"
COR_ASSEMBLY="${OUTDIR}/${ACCESSION}_corrected_man.fa"

REGION="${OUTDIR}/region.fa"
REGION_FLIPPED="${OUTDIR}/region_flipped.fa"
CHR_CORRECTED="${OUTDIR}/${CHR}_corrected.fa"

mkdir -p "${OUTDIR}"


# FUNCTIONS
fasta_to_single_line() {
    awk '/^>/ {if (NR>1) print ""; print $0; next} {printf "%s", $0} END {print ""}' "$1" > "$2"
}

rename_header() {
    awk -v chr="${CHR}" 'BEGIN{printed=0} /^>/{if(!printed){print ">" chr; printed=1} next} {print}' "$1"
}


# INDEX
samtools faidx "${ASSEMBLY}"
FAI="${ASSEMBLY}.fai"

CHR_LEN=$(awk -v c="${CHR}" '$1==c {print $2}' "${FAI}")
echo "${CHR} length: ${CHR_LEN}"

if [[ -z "${CHR_LEN}" ]]; then
    echo "Chromosome ${CHR} not found in assembly"
    exit 1
fi

if (( FLIP_END >= CHR_LEN )); then
    echo "FLIP_END is beyond chromosome length"
    exit 1
fi

# FLIP REGION
samtools faidx "${ASSEMBLY}" "${CHR}:1-${FLIP_END}" > "${REGION}"
seqkit seq -r -p -t DNA "${REGION}" > "${REGION_FLIPPED}"

# REBUILD CORRECTED CHR
# (everything BEFORE FLIP_START + flipped region)
samtools faidx "${ASSEMBLY}" "${CHR}:$((FLIP_END+1))-${CHR_LEN}" > "${CHR_CORRECTED}_tmp1.fa"

cat "${REGION_FLIPPED}" "${CHR_CORRECTED}_tmp1.fa" > "${CHR_CORRECTED}_tmp2.fa"

rename_header "${CHR_CORRECTED}_tmp2.fa" > "${CHR_CORRECTED}_tmp3.fa"
fasta_to_single_line "${CHR_CORRECTED}_tmp3.fa" "${CHR_CORRECTED}"

rm -f "${CHR_CORRECTED}_tmp1.fa" "${CHR_CORRECTED}_tmp2.fa" "${CHR_CORRECTED}_tmp3.fa"

# EXTRACT OTHER SEQUENCES
awk -v chr="${CHR}" '$1 != chr {print $1}' "${FAI}" | sort -u > "${OUTDIR}/other_seqs.txt"
samtools faidx "${ASSEMBLY}" -r "${OUTDIR}/other_seqs.txt" > "${OUTDIR}/others.fa"


# MERGE
cat "${CHR_CORRECTED}" "${OUTDIR}/others.fa" > "${COR_ASSEMBLY}"
samtools faidx "${COR_ASSEMBLY}"

# SORT ASSEMBLY
# chr first, then scaffolds, then ptg, all in numerical order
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
rm -f "${REGION}" "${REGION_FLIPPED}" "${OUTDIR}/others.fa" "${OUTDIR}/other_seqs.txt" "${CHR_CORRECTED}"

echo "Done: ${COR_ASSEMBLY}"
