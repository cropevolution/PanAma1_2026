#!/bin/bash
set -euo pipefail

# Usage:
#   ./replace_gene_names_nlr.sh N1.tsv NLR.lst ACCESSION

# Maps list of genes (NLRtracker output) to orthofinder results (N1.tsv)
# to get corresponding orthogroup for each gene so can compare across assemblies


HOGFILE=$1         # OrthoFinder N1.tsv file
GENELIST=$2        # Output from NLRtracker, NLR.lst (1 gene per line)
ACCESSION=$3       # Accession name as prefix for output files

# Output directory = directory where GENELIST is located
OUTDIR=$(dirname "$GENELIST")

OUT_TABLE="${OUTDIR}/${ACCESSION}_NLR_ortho.tsv"
OUT_HOGS="${OUTDIR}/${ACCESSION}_NLR_ortho.lst"

echo "Writing:"
echo "  - $OUT_TABLE"
echo "  - $OUT_HOGS"

############################################
# Build mapping + generate output
############################################

awk -F'\t' -v OFS='\t' \
    -v GENES="$GENELIST" \
    -v OUT_HOGS="$OUT_HOGS" \
    '
BEGIN {
    # First pass: build mapping from HOG file
}

# ---------- FIRST FILE: HOGFILE ----------
# OrthoFinder HOG table
FNR==NR {
    if (NR == 1) next  # skip header

    hog = $1

    # gene columns start at col 5
    for (i = 5; i <= NF; i++) {
        n = split($i, arr, ",")
        for (j = 1; j <= n; j++) {
            g = arr[j]
            sub(/^[ \t]+/, "", g)
            sub(/[ \t]+$/, "", g)

            if (g != "" && g != "-") {
                glower = tolower(g)
                gene2hog[glower] = hog
            }
        }
    }
    next
}

# ---------- SECOND FILE: GENELIST ----------
# Now process the list of genes (1 per line)
{
    orig = $1
    sub(/\.[0-9]+$/, "", orig)
    glower = tolower(orig)

    if (glower in gene2hog) {
        hog = gene2hog[glower]
        print orig, hog
        if (!(hog_seen[hog]++)) {
            hog_list[hog] = 1
        }
    } else {
        print orig, "NA"
    }
}
END {
    # Write HOG-only output
    for (h in hog_list)
        print h > OUT_HOGS
}
' "$HOGFILE" "$GENELIST" > "$OUT_TABLE"
