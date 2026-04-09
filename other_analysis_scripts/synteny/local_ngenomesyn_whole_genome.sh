#!/bin/bash
set -euo pipefail

# Need to run script locally not on RAMSES

NGS="/Users/ellaludwig/Documents/tools/NGenomeSyn/bin/GetTwoGenomeSyn.pl"
MINIMAP_BIN="/opt/homebrew/bin"
OUTDIR="/Users/ellaludwig/hpc_mount/arc/runs/panama1/synteny/ngenomesyn"

# =========================
# Genome FASTA definitions
# =========================

AM01113="/Users/ellaludwig/hpc_mount/arc/runs/AM01113_assembly/correct_assembly/AM01113_chrom.fa"
HYPOV3="/Users/ellaludwig/hpc_mount/arc/runs/panama1/hypov3/hypov3_chrom.fa"
AM01080="/Users/ellaludwig/hpc_mount/arc/runs/AM01080_assembly/correct_assembly/AM01080_chrom.fa"
AM01297="/Users/ellaludwig/hpc_mount/arc/runs/AM01297_assembly/correct_assembly/AM01297_chrom.fa"
AM00588="/Users/ellaludwig/hpc_mount/arc/runs/AM00588_assembly/correct_assembly/AM00588_chrom.fa"
AM00359="/Users/ellaludwig/hpc_mount/arc/runs/AM00359_assembly/correct_assembly/AM00359_chrom.fa"

MINLEN=50000

# =========================
# Pairwise comparisons
# Order matters: A = top, B = bottom
# =========================

echo "Running AM01113 (top) vs hypov3 (bottom)"
perl "${NGS}" \
  -InGenomeA "${AM01113}" \
  -InGenomeB "${HYPOV3}" \
  -OutPrefix "${OUTDIR}/AM01113_to_hypov3" \
  -MappingBin minimap2 \
  -BinDir "${MINIMAP_BIN}" \
  -MinLenA "${MINLEN}" \
  -MinLenB "${MINLEN}"

echo "Running hypov3 (top) vs AM01080 (bottom)"
perl "${NGS}" \
  -InGenomeA "${HYPOV3}" \
  -InGenomeB "${AM01080}" \
  -OutPrefix "${OUTDIR}/hypov3_to_AM01080" \
  -MappingBin minimap2 \
  -BinDir "${MINIMAP_BIN}" \
  -MinLenA "${MINLEN}" \
  -MinLenB "${MINLEN}"

echo "Running AM01080 (top) vs AM01297 (bottom)"
perl "${NGS}" \
  -InGenomeA "${AM01080}" \
  -InGenomeB "${AM01297}" \
  -OutPrefix "${OUTDIR}/AM01080_to_AM01297" \
  -MappingBin minimap2 \
  -BinDir "${MINIMAP_BIN}" \
  -MinLenA "${MINLEN}" \
  -MinLenB "${MINLEN}"

echo "Running AM01297 (top) vs AM00588 (bottom)"
perl "${NGS}" \
  -InGenomeA "${AM01297}" \
  -InGenomeB "${AM00588}" \
  -OutPrefix "${OUTDIR}/AM01297_to_AM00588" \
  -MappingBin minimap2 \
  -BinDir "${MINIMAP_BIN}" \
  -MinLenA "${MINLEN}" \
  -MinLenB "${MINLEN}"

echo "Running AM00588 (top) vs AM00359 (bottom)"
perl "${NGS}" \
  -InGenomeA "${AM00588}" \
  -InGenomeB "${AM00359}" \
  -OutPrefix "${OUTDIR}/AM00588_to_AM00359" \
  -MappingBin minimap2 \
  -BinDir "${MINIMAP_BIN}" \
  -MinLenA "${MINLEN}" \
  -MinLenB "${MINLEN}"

echo "All NGenomeSyn pairwise runs completed successfully."
