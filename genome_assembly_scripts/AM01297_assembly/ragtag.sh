#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM01297_assembly/logs/ragtag.txt
#SBATCH -e runs/AM01297_assembly/logs/ragtag.err
#SBATCH -t 00:10:00
#SBATCH -J ragtag_AM01297
#SBATCH --mem 10g
#SBATCH --ntasks=12

########################

# Activate environment for RagTag
micromamba activate /scratch/eludwig2/micromamba/envs/ragtag-env

# Define variables
ACCESSION="AM01297"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
OUTDIR="${BASEDIR}/runs/${ACCESSION}_assembly/scaffold_assembly"
REFERENCE="/projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/Ahypochondriacus_v3.softmasked.fasta"
ASSEMBLY="${BASEDIR}/runs/${ACCESSION}_assembly/filter_assembly/${ACCESSION}_filtered.fa"

mkdir -p ${OUTDIR}

# remove any old files
rm "${OUTDIR}"/*ragtag.scaffold* "${OUTDIR}"/*chrom.fasta "${OUTDIR}"/*nonchrom.fasta

# Run RagTag scaffold
ragtag.py scaffold -u -t 12 -o ${OUTDIR} ${REFERENCE} ${ASSEMBLY}

echo "Post-processing: renaming output files, removing _RagTag suffix from fasta, sorting assembly"

# Rename output files
for file in "${OUTDIR}"/*; do
    mv "$file" "${OUTDIR}/${ACCESSION}.$(basename "$file")"
done

# Remove _RagTag suffix from scaffold headers directly
INPUT="${OUTDIR}/${ACCESSION}.ragtag.scaffold.fasta"
awk '/^>/ {gsub(/_RagTag$/, "");} {print}' ${INPUT} > "${INPUT}.tmp" && mv "${INPUT}.tmp" ${INPUT}

# Sort assembly file so chr first, then scaffold, then ptg all in numerical order
awk '
BEGIN {OFS="\t"}
{
    header = $0
    getline seq

    if (header ~ /^>chr_/) {
        type = 1
        sub(/^>chr_/,"",header)
        num = header+0
    }
    else if (header ~ /^>scaffold_/) {
        type = 2
        sub(/^>scaffold_/,"",header)
        num = header+0
    }
    else {
        type = 3
        num = 0   # keep ptg relative order
    }

    print type, num, $0, seq
}' "${INPUT}" \
| sort -k1,1n -k2,2n \
| awk -F"\t" '{print $3; print $4}' \
> "${INPUT}.sorted" && mv "${INPUT}.sorted" "${INPUT}"

echo "Running assembly stats"
# load BBMap module
module purge
module load bio/BBMap/39.01-GCC-12.2.0

# Run stats.sh
stats.sh -Xmx4g \
        in="${OUTDIR}/${ACCESSION}.ragtag.scaffold.fasta" \
        > "${BASEDIR}/runs/${ACCESSION}_assembly/assess_assembly/post_scaffolding/assembly_stats_ragtag.txt"
echo "Finished."

