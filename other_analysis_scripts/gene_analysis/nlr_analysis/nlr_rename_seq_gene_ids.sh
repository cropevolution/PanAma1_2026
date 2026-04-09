#!/usr/bin/env bash
set -euo pipefail

# ===============================
# CONFIG
# ===============================

OUTDIR="/scratch/eludwig2/nlr"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"

ACCESSIONS=("AM01113" "hypov3" "AM01080" "AM01297" "AM00588" "AM00359")

get_assembly_path () {
    local ACC="$1"

    if [[ "${ACC}" == "hypov3" ]]; then
        echo "${BASEDIR}/runs/syri/hypov3_chrom.fa"
    else
        echo "${BASEDIR}/runs/${ACC}_assembly/correct_assembly/${ACC}_chrom.fa"
    fi
}

get_gff_path () {
    local ACC="$1"
    echo "${BASEDIR}/runs/panama1/nlrtracker/${ACC}/${ACC}_nlr_extracted.gff"
}

mkdir -p "${OUTDIR}"

# ===============================
# MAIN LOOP
# ===============================

for ACCESSION in "${ACCESSIONS[@]}"; do
    echo "=== Processing ${ACCESSION} ==="

    ASSEMBLY="$(get_assembly_path "${ACCESSION}")"
    GFF="$(get_gff_path "${ACCESSION}")"

    OUTFA="${OUTDIR}/${ACCESSION}_chrom.prefixed.fa"
    OUTGFF="${OUTDIR}/${ACCESSION}.prefixed.gff3"

    # --------------------------------
    # Rename FASTA headers
    # --------------------------------
    # >chr_7  →  >AM00588_chr_7
    awk -v acc="${ACCESSION}" '
        BEGIN { OFS="" }
        /^>/ {
            sub(/^>/, "", $0)
            print ">", acc, "_", $0
            next
        }
        { print }
    ' "${ASSEMBLY}" > "${OUTFA}"

    # --------------------------------
    # Rename GFF3 seq column
    # --------------------------------
    # Only modify column 1, skip comments
    awk -v acc="${ACCESSION}" '
        BEGIN { FS=OFS="\t" }
        /^#/ { print; next }
        {
            $1 = acc "_" $1
            print
        }
    ' "${GFF}" > "${OUTGFF}"

    echo "Wrote:"
    echo "  ${OUTFA}"
    echo "  ${OUTGFF}"
    echo

done

echo "Done."
