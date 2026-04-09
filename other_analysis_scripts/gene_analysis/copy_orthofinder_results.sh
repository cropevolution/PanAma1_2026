#!/bin/bash

# Define source and destination directories
SRC_DIR="/scratch/eludwig2/orthofinder/with_outgroup/primary_transcripts/OrthoFinder/Results_Dec14"
DEST_DIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs/panama1/orthofinder/with_outgroup"

# Create destination directory if it doesn't exist
mkdir -p "${DEST_DIR}"

# List of folders to copy
folders=(
  Comparative_Genomics_Statistics
  Orthogroup_Sequences
  Orthologues
  Resolved_Gene_Trees
  Gene_Duplication_Events
  Orthogroups
  Phylogenetic_Hierarchical_Orthogroups
  Species_Tree
)

# Loop through folders and copy
for f in "${folders[@]}"; do
    if [ -d "${SRC_DIR}/${f}" ]; then
        echo "Copying ${f}..."
        cp -r "${SRC_DIR}/${f}" "${DEST_DIR}/"
    else
        echo "WARNING: Folder ${f} not found in source directory!"
    fi
done

echo "Finished copying Orthofinder results."
