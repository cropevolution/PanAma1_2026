#!/usr/bin/env bash

# Output file
OUTFILE="runs/panama1/nlrtracker/all_NLR.lst"

# List of accessions
ACCESSIONS=(AM01113 hypov3 AM01080 AM01297 AM00588 AM00359)

# Empty the output file first
> "${OUTFILE}"

# Loop and concatenate
for ACC in "${ACCESSIONS[@]}"; do
    FILE="runs/panama1/nlrtracker/${ACC}/NLR.lst"
    
    if [[ -f "${FILE}" ]]; then
        cat "${FILE}" >> "${OUTFILE}"
    else
        echo "Warning: ${FILE} not found" >&2
    fi
done


GENES="runs/panama1/nlrtracker/all_NLR.lst"
ORTHO="runs/panama1/orthofinder/with_outgroup/Phylogenetic_Hierarchical_Orthogroups/N1.tsv"
OUT="runs/panama1/nlrtracker/NLR_orthos.tsv"

awk -F'\t' '
BEGIN {
    # load gene list into hash
    while ((getline < "'"${GENES}"'") > 0) {
        gsub(/\r/, "")
        genes[$1] = 1
    }
}
NR==1 { print; next }  # keep header

{
    keep = 0
    for (i = 4; i <= NF; i++) {              # skip first 3 metadata columns
        n = split($i, arr, /, */)
        for (j = 1; j <= n; j++) {
            if (arr[j] in genes) {
                keep = 1
                break
            }
        }
        if (keep) break
    }
    if (keep) print
}
' "${ORTHO}" > "${OUT}"
