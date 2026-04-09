#!/bin/bash

set -euo pipefail

# Usage: ./merge_func_anno.sh output.txt input1.results.txt input2.results.txt input3.results.txt ...

# Merge functional gene annotation files

if [ "$#" -lt 3 ]; then
    echo "Usage: $0 output.txt input1.results.txt input2.results.txt [input3.results.txt ...]"
    exit 1
fi

out=$1
shift
files=("$@")

# Write header from the first file
head -n 1 "${files[0]}" > "$out"

# Append all files, skipping their header
for f in "${files[@]}"; do
    tail -n +2 "$f"
done | sort -u >> "$out"


# Count unique gene identifiers (column 3) across input files
(
  for f in "${files[@]}"; do
    tail -n +2 "$f" | cut -f3 | sed "s/^'//; s/'$//" | grep -v -E "^$|^unknown_amaranthus"
  done
) | sort | uniq | wc -l

# Count unique gene identifiers in merged file
tail -n +2 "$out" | cut -f3 | sed "s/^'//; s/'$//" | grep -v -E "^$|^unknown_amaranthus" \
    | sort | uniq | wc -l


# Define output filename for gene names
gene_out="$(dirname "$out")/$(basename "$out" | sed 's/\.[^.]*$//')_gene_names_only.tsv"

# Write unique gene names to a file
cut -f3 "$out" \
  | sed "s/^'//; s/'$//" \
  | grep -v -E "^$|^unknown_amaranthus" \
  | grep -Ei '^(a_|ahq)[A-Za-z0-9_]*(\.[0-9]+)?$' \
  | sort | uniq \
  > "$gene_out"


echo "Unique genes list written to $gene_out"
