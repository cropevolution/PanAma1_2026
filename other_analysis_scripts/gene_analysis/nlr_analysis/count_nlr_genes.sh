#!/usr/bin/env bash

set -euo pipefail

BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs/panama1/nlrtracker"
OUTPUT="${BASEDIR}/nlr_counts.tsv"

# make header in output file
echo -e "accession\tnlr_genes" > "${OUTPUT}"

for DIR in "${BASEDIR}"/*; do
    [[ -d "${DIR}" ]] || continue

    ACCESSION=$(basename "${DIR}")
    FILE="${DIR}/NLR.lst"

    if [[ -f "${FILE}" ]]; then
        COUNT=$(sort -u "${FILE}" | wc -l)
    else
        COUNT="NA"
        echo "Warning: missing ${FILE}" >&2
    fi

    echo -e "${ACCESSION}\t${COUNT}" >> "${OUTPUT}"
done

echo "Done. Output written to ${OUTPUT}"
