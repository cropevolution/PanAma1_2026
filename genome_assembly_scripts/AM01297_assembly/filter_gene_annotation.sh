#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM01297_assembly/logs/filter_annotation.txt
#SBATCH -e runs/AM01297_assembly/logs/filter_annotation.err
#SBATCH -J filter_annotation_AM01297
#SBATCH -t 00:05:00
#SBATCH --mem=1gb

##########################################

set -euo pipefail

# Load modules
module load lang/Python/3.11.3-GCCcore-12.3.0
module load bio/Biopython/1.83-foss-2023a

# Set variables
ACCESSION="AM01297"
OUTDIR="runs/${ACCESSION}_assembly/annotate_genes"
ASSEMBLY="runs/${ACCESSION}_assembly/annotate_repeats/${ACCESSION}_softmasked.fa"
GFF="${OUTDIR}/${ACCESSION}_unfiltered.genes.gff3"
GTF="${OUTDIR}/${ACCESSION}_unfiltered.genes.gtf"
CDS="${OUTDIR}/${ACCESSION}_unfiltered.genes.cds.fa"
PREFIX="${OUTDIR}/${ACCESSION}.genes"
FILTERED_GFF="${PREFIX}.gff3"
FILTERED_GTF="${PREFIX}.gtf"
FILTERED_PROT="${PREFIX}.prot.fa"
FILTERED_CDS="${PREFIX}.cds.fa"
INVALID_GENES="${OUTDIR}/invalid_gene_ids.txt"

# Convert GFF to GTF and extract CDS
echo "Converting GFF to GTF"
gffread -v -T --keep-genes "${GFF}" -o "${GTF}"

echo "Extracting CDS sequences"
gffread \
        -x "${CDS}" \
	-g "${ASSEMBLY}" \
	"${GTF}"

# Check CDS for invalid genes
echo "Running CDS check for invalid genes"

python << PYCODE
import re
from Bio import SeqIO
from collections import Counter
from pathlib import Path

cds_fasta = Path("${CDS}")
out_dir = cds_fasta.parent

valid_start = {"ATG"}
valid_stop = {"TAA", "TAG", "TGA"}

valid_ids = []
invalid_ids = []
invalid_records = []
invalid_reasons = {}
reason_counter = Counter()
total_genes = 0

for record in SeqIO.parse(str(cds_fasta), "fasta"):

    total_genes += 1
    seq = str(record.seq).upper()
    gene_id = re.sub(r"\.\d+$", "", record.id)

    reasons = []

    if seq[:3] not in valid_start:
        reasons.append("invalid_start_codon")

    if seq[-3:] not in valid_stop:
        reasons.append("invalid_stop_codon")

    internal = [seq[i:i+3] for i in range(3, len(seq)-3, 3)]
    if any(c in valid_stop for c in internal):
        reasons.append("internal_stop_codons")

    if reasons:
        invalid_ids.append(gene_id)
        invalid_records.append(record)
        invalid_reasons[gene_id] = ";".join(reasons)
        reason_counter.update(reasons)
    else:
        valid_ids.append(gene_id)

# Write outputs
with open(out_dir / "valid_gene_ids.txt", "w") as f:
    for gid in valid_ids:
        f.write(gid + "\\n")

with open(out_dir / "invalid_gene_ids.txt", "w") as f:
    for gid in invalid_ids:
        f.write(gid + "\\n")

SeqIO.write(invalid_records, out_dir / "invalid_genes.fasta", "fasta")

with open(out_dir / "invalid_gene_reasons.tsv", "w") as f:
    f.write("gene_id\treason\n")
    for gid, reason in invalid_reasons.items():
        f.write(f"{gid}\t{reason}\n")

with open(out_dir / "invalid_gene_summary.tsv", "w") as f:
    f.write("issue\tcount\n")
    for issue in ["invalid_start_codon", "invalid_stop_codon", "internal_stop_codons"]:
        f.write(f"{issue}\t{reason_counter.get(issue, 0)}\n")

print("=== CDS check complete ===")
print(f"Total CDS: {total_genes}")
print(f"Valid: {len(valid_ids)}")
print(f"Invalid: {len(invalid_ids)}")
PYCODE

# Filter GFF
echo "Filtering GFF"

if [ ! -s "${INVALID_GENES}" ]; then
    echo "No invalid genes found — copying GFF"
    cp "${GFF}" "${FILTERED_GFF}"
else
    awk '
    NR==FNR {bad[$1]; next}
    {
        keep=1
        for (id in bad) {
            if ($0 ~ id"([.;]|$)") {keep=0; break}
        }
        if (keep) print
    }
    ' "${INVALID_GENES}" "${GFF}" > "${FILTERED_GFF}"
fi

# Generate filtered files
echo "Generating filtered GTF/CDS/protein"

gffread -v -T "${FILTERED_GFF}" -o "${FILTERED_GTF}"

gffread \
        -y "${FILTERED_PROT}" \
        -x "${FILTERED_CDS}" \
        -g "${ASSEMBLY}" \
        "${FILTERED_GTF}"

before=$(gffread -E ${GFF} -o /dev/null 2>&1 | grep "loaded" | awk '{print $3}')
after=$(gffread -E ${FILTERED_GFF} -o /dev/null 2>&1 | grep "loaded" | awk '{print $3}')
echo "Removed transcripts: $((before-after))"

# Remove temp files
echo "Removing temporary unfiltered files"
rm "${CDS}"
rm "${GTF}"

echo "Final outputs:"
echo "${FILTERED_GFF}"
echo "${FILTERED_GTF}"
echo "${FILTERED_PROT}"
echo "${FILTERED_CDS}"

echo "Done."
