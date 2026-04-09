#!/bin/bash -l
set -euo pipefail

# =========================
# Accessions and prefixes
# =========================
ACCESSIONS=("AM01113" "hypov3" "AM01080" "AM01297" "AM00588" "AM00359")
PREFIXES=("hb" "hp" "hp" "cr" "ca" "qu")

BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"

# Output directory for MCScanX inputs
OUTDIR="${BASEDIR}/runs/panama1/synteny/mcscanx"
mkdir -p "${OUTDIR}"

COMBINED_BED="${OUTDIR}/panama1.bed"
> "${COMBINED_BED}"

# =========================
# Per-genome processing
# =========================
for i in "${!ACCESSIONS[@]}"; do
    ACC="${ACCESSIONS[$i]}"
    PREF="${PREFIXES[$i]}"

    if [[ "${ACC}" == "hypov3" ]]; then
        GFF="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.gff"
        ASSEMBLY="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
    else
        GFF="${BASEDIR}/runs/${ACC}_assembly/annotate_genes/${ACC}.filtered.gff3"
        ASSEMBLY="${BASEDIR}/runs/${ACC}_assembly/annotate_repeats/${ACC}_softmasked.fa"
    fi

    CHROM_GFF="${OUTDIR}/${ACC}.chrom.gff3"
    OUTBED="${OUTDIR}/${ACC}.gff"
    PROTEIN_FASTA="${OUTDIR}/${ACC}.chrom.prot.fa"

    echo "Processing ${ACC} (prefix ${PREF})"

    # ---------------------------------
    # Keep only chromosome genes
    # ---------------------------------
    awk '$1 ~ /^#/ || $1 ~ /^chr_[1-9]$/ || $1 ~ /^chr_1[0-6]$/' \
        "${GFF}" > "${CHROM_GFF}"

    # ---------------------------------
    # Create MCScanX BED-style file
    # chr  start  end  gene
    # ---------------------------------
    awk -v pref="${PREF}" -v OFS="\t" '
        $3 == "gene" {
            if ($9 ~ /ID=([^;]+)/) {
                id=$9
                sub(/.*ID=/, "", id)
                sub(/;.*$/, "", id)
            } else {
                next
            }
            chr=$1
            sub(/^chr_/, "", chr)
            print pref chr, id, $4, $5
        }
    ' "${CHROM_GFF}" | sort -k1,1V -k2,2n > "${OUTBED}"

    cat "${OUTBED}" >> "${COMBINED_BED}"

    # ---------------------------------
    # Extract protein FASTA (chrom genes only)
    # ---------------------------------
    gffread \
        -y "${PROTEIN_FASTA}" \
        -g "${ASSEMBLY}" \
        "${CHROM_GFF}"

    # Clean protein IDs (strip transcript suffixes)
    tmp="${PROTEIN_FASTA}.tmp"
    awk '/^>/{sub(/\..*$/,"",$0)}1' "${PROTEIN_FASTA}" > "${tmp}"
    mv "${tmp}" "${PROTEIN_FASTA}"

done

# =========================
# Pairwise combined BEDs
# =========================
echo "Creating pairwise combined BEDs…"

for ((i=0; i<${#ACCESSIONS[@]}-1; i++)); do
    ACC="${ACCESSIONS[$i]}"
    NEXT_ACC="${ACCESSIONS[$((i+1))]}"

    PAIR_BED="${OUTDIR}/${ACC}_vs_${NEXT_ACC}.gff"

    echo "  → ${PAIR_BED}"
    cat "${OUTDIR}/${ACC}.gff" \
        "${OUTDIR}/${NEXT_ACC}.gff" \
        | sort -k1,1V -k2,2n > "${PAIR_BED}"
done

# Cleanup per-genome BEDs
for ACC in "${ACCESSIONS[@]}"; do
    rm -f "${OUTDIR}/${ACC}.gff"
done

echo "Done. MCScanX inputs written to ${OUTDIR}"
