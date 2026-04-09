#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM00359_assembly/logs/filter_organelles.out
#SBATCH -e runs/AM00359_assembly/logs/filter_organelles.err
#SBATCH -J filter_organelles_AM00359
#SBATCH -t 00:10:00
#SBATCH --cpus-per-task=12
#SBATCH --mem=12g

###############################################

module load bio/minimap2/2.28-GCCcore-13.2.0 bio/seqtk/1.4-GCC-13.2.0

# Set variables
ACCESSION="AM00359"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
MITO="${BASEDIR}/${ACCESSION}_assembly/organelles/${ACCESSION}.mito.ctg.fasta"
PLASTID="${BASEDIR}/${ACCESSION}_assembly/organelles/${ACCESSION}.pltd.ctg.fasta"
MITO_RENAMED="${BASEDIR}/${ACCESSION}_assembly/organelles/${ACCESSION}.mito.ctg.renamed.fasta"
PLASTID_RENAMED="${BASEDIR}/${ACCESSION}_assembly/organelles/${ACCESSION}.pltd.ctg.renamed.fasta"
ASSEMBLY="${BASEDIR}/${ACCESSION}_assembly/assembly/${ACCESSION}.asm.bp.p_ctg.fa"
OUTDIR="${BASEDIR}/${ACCESSION}_assembly/filter_assembly"
ORG_COMBINED="${OUTDIR}/${ACCESSION}_organelles.fa"
PAF_OUT="${OUTDIR}/${ACCESSION}_to_org.paf"
FILTER_TABLE="${OUTDIR}/${ACCESSION}_org_hits.tsv"
REMOVE_LIST="${OUTDIR}/${ACCESSION}_contigs_to_remove.txt"
FINAL_ASSEMBLY="${OUTDIR}/${ACCESSION}_filtered.fa"
THREADS=12
MIN_ID=90
MIN_QCOV=70

# Create output directory if it doesn't exist
mkdir -p ${OUTDIR}

cd ${OUTDIR}

sed -E 's/^>([^ \t]+)/>pt_\1/' ${PLASTID} > ${PLASTID_RENAMED}
sed -E 's/^>([^ \t]+)/>mt_\1/' ${MITO} > ${MITO_RENAMED}

echo "===== Combining organellar genomes ====="
echo "MITO = ${MITO_RENAMED}"
echo "CHLORO = ${PLASTID_RENAMED}"
cat ${MITO_RENAMED} ${PLASTID_RENAMED} > ${ORG_COMBINED}

echo "===== Mapping nuclear assembly to organelles with minimap2 ====="
minimap2 -x asm5 -t ${THREADS} ${ORG_COMBINED} ${ASSEMBLY} > ${PAF_OUT}

echo "===== Parsing PAF to identify organellar contigs ====="
awk -v MIN_ID=${MIN_ID} -v MIN_QCOV=${MIN_QCOV} '
BEGIN { OFS="\t" }
{
    qname=$1; qlen=$2; qstart=$3; qend=$4;
    mlen=$10; blen=$11;

    identity = (mlen / blen) * 100;
    qcov = ((qend - qstart) / qlen) * 100;

    if (identity >= MIN_ID && qcov >= MIN_QCOV)
        print qname, identity, qcov;
}
' ${PAF_OUT} > ${FILTER_TABLE}

echo "===== Extracting contigs to remove ====="
cut -f1 ${FILTER_TABLE} | sort -u > ${REMOVE_LIST}

echo "===== Removing organellar contigs from final assembly ====="
# List of all contigs in assembly
grep ">" ${ASSEMBLY} | sed 's/>//' > all_contigs.txt

# Keep only contigs NOT in REMOVE_LIST
grep -v -w -f ${REMOVE_LIST} all_contigs.txt > keep_contigs.txt

# Extract sequences
seqtk subseq ${ASSEMBLY} keep_contigs.txt > ${FINAL_ASSEMBLY}

rm all_contigs.txt keep_contigs.txt

echo "===== Finished. Cleaned assembly written to: ${FINAL_ASSEMBLY} ====="
echo "Contigs removed: $(wc -l < ${REMOVE_LIST})"

echo "Running assembly stats on filtered assembly ..."

#Unload previously loaded modules and load BBMap module (not compatible)
module purge
module load bio/BBMap/39.01-GCC-12.2.0

mkdir -p "${BASEDIR}/${ACCESSION}_assembly/assess_assembly/pre_scaffolding/"

# Run stats.sh
stats.sh -Xmx4g \
        in=${FINAL_ASSEMBLY} > "${BASEDIR}/${ACCESSION}_assembly/assess_assembly/pre_scaffolding/assembly_stats_filtered.txt"
echo "Finished."
