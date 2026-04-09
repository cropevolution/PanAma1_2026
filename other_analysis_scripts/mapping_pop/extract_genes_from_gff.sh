#!/bin/bash

set -euo pipefail

# Usage:
#	bash extract_genes_from_gff.sh <transcripts.txt> <input.gff3> <output_path/prefix>

# Extract certain genes from GFF3 annotation file based on list of transcripts
# Takes list of transcripts, extracts their corresponding genes,
# filters a GFF3 annotation file to keep only those genes (and all their features),
# and then creates a BED file of those genes.


if [[ $# -ne 3 ]]; then
    echo "Usage: $0 <transcripts.txt> <input.gff3> <output_dir/prefix>"
    exit 1
fi

TRANSCRIPT_LIST="$1"
GFF_IN="$2"
OUT_PREFIX="$3"

# Define output files based on directory + prefix
GFF_OUT="${OUT_PREFIX}.gff"
BED_OUT="${OUT_PREFIX}.bed"

# Get unique gene IDs from transcript list
GENE_LIST=$(mktemp)
awk -F. '{print $1}' "${TRANSCRIPT_LIST}" | sort -u > "${GENE_LIST}"

# Subset GFF to keep only selected genes (all features)
awk -F'\t' -v genes_file="${GENE_LIST}" '
BEGIN {
    while ((getline line < genes_file) > 0) {
        genes[line] = 1
    }
    OFS="\t"
}
# Keep GFF headers
/^##/ { print; next }
# Keep gene lines if gene is in list
$3 == "gene" {
    match($9, /ID=([^;]+)/, m)
    if (m[1] in genes) print
    next
}
# Keep other features if Parent gene is in list
{
    match($9, /Parent=([^;]+)/, m)
    parent_gene = m[1]
    sub(/\.[0-9]+$/, "", parent_gene)
    if (parent_gene in genes) print
}
' "${GFF_IN}" > "${GFF_OUT}"

rm "${GENE_LIST}"

echo "Subset GFF written to: ${GFF_OUT}"

# Convert gene entries to BED format
awk -F'\t' '
$3=="gene" {
    match($9, /ID=([^;]+)/, m)
    print $1 "\t" ($4-1) "\t" $5 "\t" m[1] "\t.\t" $7
}
' "$GFF_OUT" > "$BED_OUT"

echo "BED file written to: ${BED_OUT}"
