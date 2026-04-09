#!/bin/bash -l
set -euo pipefail

ACCESSION="AM00588"
OUTDIR="runs/${ACCESSION}_assembly/correct_assembly"
ASSEMBLY="${OUTDIR}/AM00588_corrected.fa"
COR_ASSEMBLY="${OUTDIR}/AM00588_corrected_man.fa"

cp ${ASSEMBLY} ${COR_ASSEMBLY}

### No manual correction to do, so just order chromosomes, scaffolds, contigs

# Sort assembly file so chr first, then scaffold, then ptg all in numerical order
awk '
BEGIN {OFS="\t"}
{
    header = $0
    getline seq

    if (header ~ /^>chr_/) {
        type = 1
        sub(/^>chr_/,"",header)
        num = header+0
    }
    else if (header ~ /^>scaffold_/) {
        type = 2
        sub(/^>scaffold_/,"",header)
        num = header+0
    }
    else {
        type = 3
        num = 0   # keep ptg relative order
    }

    print type, num, $0, seq
}' "${COR_ASSEMBLY}" \
| sort -k1,1n -k2,2n \
| awk -F"\t" '{print $3; print $4}' \
> "${COR_ASSEMBLY}.sorted" && mv "${COR_ASSEMBLY}.sorted" "${COR_ASSEMBLY}"

# Chromosomes only
awk '/^>chr_/ {print; getline seq; print seq}' "${COR_ASSEMBLY}" > "${OUTDIR}/${ACCESSION}_chrom.fa"

# Non-chromosomes
awk '/^>chr_/ {getline; next} {print; getline seq; print seq}' "${COR_ASSEMBLY}" > "${OUTDIR}/${ACCESSION}_nonchrom.fa"

