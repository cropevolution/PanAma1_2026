#!/bin/bash
set -euo pipefail

# Load necessary modules
module load bio/minimap2/2.26-GCCcore-12.2.0
module load vis/ImageMagick/7.1.0-53-GCCcore-12.2.0

cd /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
SCRIPT="/home/eludwig2/tools/NGenomeSyn/bin/GetTwoGenomeSyn.pl"
OUTDIR="runs/panama1/synteny/ngenomesyn"

# =========================
# Genome FASTA definitions
# =========================

AM01113="runs/AM01113_assembly/correct_assembly/AM01113_chrom.fa"
HYPOV3="runs/panama1/hypov3/hypov3_chrom.fa"
AM01080="runs/AM01080_assembly/correct_assembly/AM01080_chrom.fa"
AM01297="runs/AM01297_assembly/correct_assembly/AM01297_chrom.fa"
AM00588="runs/AM00588_assembly/correct_assembly/AM00588_chrom.fa"
AM00359="runs/AM00359_assembly/correct_assembly/AM00359_chrom.fa"

THREADS=32
MINLEN=250000

# =========================
# Pairwise comparisons
# =========================

echo "Running AM01113 (top) vs hypov3 (bottom)"
perl "${SCRIPT}" \
  -InGenomeA "${AM01113}" \
  -InGenomeB "${HYPOV3}" \
  -OutPrefix "${OUTDIR}/AM01113_to_hypov3" \
  -MappingBin minimap2 \
  -NumThreads "${THREADS}" \
  -MinAlnLen "${MINLEN}"

echo "Running hypov3 (top) vs AM01080 (bottom)"
perl "${SCRIPT}" \
  -InGenomeA "${HYPOV3}" \
  -InGenomeB "${AM01080}" \
  -OutPrefix "${OUTDIR}/hypov3_to_AM01080" \
  -MappingBin minimap2 \
  -NumThreads "${THREADS}" \
  -MinAlnLen "${MINLEN}"

echo "Running AM01080 (top) vs AM01297 (bottom)"
perl "${SCRIPT}" \
  -InGenomeA "${AM01080}" \
  -InGenomeB "${AM01297}" \
  -OutPrefix "${OUTDIR}/AM01080_to_AM01297" \
  -MappingBin minimap2 \
  -NumThreads "${THREADS}" \
  -MinAlnLen "${MINLEN}"

echo "Running AM01297 (top) vs AM00588 (bottom)"
perl "${SCRIPT}" \
  -InGenomeA "${AM01297}" \
  -InGenomeB "${AM00588}" \
  -OutPrefix "${OUTDIR}/AM01297_to_AM00588" \
  -MappingBin minimap2 \
  -NumThreads "${THREADS}" \
  -MinAlnLen "${MINLEN}"

echo "Running AM00588 (top) vs AM00359 (bottom)"
perl "${SCRIPT}" \
  -InGenomeA "${AM00588}" \
  -InGenomeB "${AM00359}" \
  -OutPrefix "${OUTDIR}/AM00588_to_AM00359" \
  -MappingBin minimap2 \
  -NumThreads "${THREADS}" \
  -MinAlnLen "${MINLEN}"

echo "All NGenomeSyn pairwise runs completed successfully."

for linkfile in "${OUTDIR}"/*.link; do
    echo "Rewriting ${linkfile} with chromosome colors"

    tmpfile="$(mktemp)"

    awk -v OFS="\t" '
        BEGIN {
            color["chr_1"]  = "#FC9CB7"
            color["chr_2"]  = "#64CFE7"
            color["chr_3"]  = "#945217"
            color["chr_4"]  = "#E61921"
            color["chr_5"]  = "#FF7F00"
            color["chr_6"]  = "#FFC107"
            color["chr_7"]  = "#13B00E"
            color["chr_8"]  = "#2567FF"
            color["chr_9"]  = "#750787"
            color["chr_10"] = "#DA3F44"
            color["chr_11"] = "#FF9955"
            color["chr_12"] = "#D462A4"
            color["chr_13"] = "#A40161"
            color["chr_14"] = "#1D8D6E"
            color["chr_15"] = "#39D587"
            color["chr_16"] = "#74A5D7"
        }
	{
            chr = $1
            if (chr in color) {
                $7 = "fill=" color[chr]
                $8 = "stroke=" color[chr]
            }
            print
        }
    ' "${linkfile}" > "${tmpfile}"

    mv "${tmpfile}" "${linkfile}"
done

echo "All .link files updated in place"

echo "Running NGenomeSyn to make final figure"

cd ${OUTDIR}
/home/eludwig2/tools/NGenomeSyn/bin/NGenomeSyn -InConf config.txt -OutPut panama1

echo "Done"
