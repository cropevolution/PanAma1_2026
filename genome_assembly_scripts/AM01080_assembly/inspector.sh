#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM01080_assembly/logs/inspector.txt
#SBATCH -e runs/AM01080_assembly/logs/inspector.err
#SBATCH -t 04:00:00
#SBATCH -J inspector_AM01080
#SBATCH --mem=64g
#SBATCH --cpus-per-task=32

########################

# Load necessary modules
micromamba activate /scratch/eludwig2/micromamba/envs/statsmodels-env
module load lang/Python/3.10.4-GCCcore-11.3.0 bio/Pysam/0.19.1-GCC-11.3.0 bio/minimap2/2.24-GCCcore-11.3.0 bio/SAMtools/1.16.1-GCC-11.3.0 bio/Flye/2.9.2-GCC-11.3.0

# Define variables
ACCESSION="AM01080"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
ASSEMBLY="${BASEDIR}/runs/${ACCESSION}_assembly/scaffold_assembly/${ACCESSION}.ragtag.scaffold.fasta"
READS="${BASEDIR}/runs/${ACCESSION}_assembly/bam2fastq/${ACCESSION}_hifi.fastq.gz"
OUTDIR="${BASEDIR}/runs/${ACCESSION}_assembly/correct_assembly"
TMPDIR="/scratch/eludwig2/inspector/${ACCESSION}"

# Create output directory if it doesn't exist
mkdir -p ${OUTDIR} ${TMPDIR}

# run inspector
inspector.py -c ${ASSEMBLY} -r ${READS} -o ${TMPDIR} -d hifi -t 32

inspector-correct.py -i ${TMPDIR} --datatype pacbio-raw -o ${TMPDIR} -t 32

# copy output files to outdir
cp ${TMPDIR}/* ${OUTDIR}/

# rename corrected assembly
mv "${OUTDIR}/contig_corrected.fa" "${OUTDIR}/${ACCESSION}_corrected.fa"
rm "${OUTDIR}/read_to_contig.bam" "${OUTDIR}/read_to_contig.bam.bai" # remove big bam file and its index

echo "Running assembly stats on assembly"

# load BBMap module
module purge
module load bio/BBMap/39.01-GCC-12.2.0

# Run stats.sh
stats.sh -Xmx4g \
        in="${OUTDIR}/${ACCESSION}_corrected.fa" \
        > "${BASEDIR}/runs/${ACCESSION}_assembly/assess_assembly/post_scaffolding/assembly_stats_corrected.txt"
echo "Finished."


echo "Creating separate files for chromosome scaffolds and non-chromosome scaffolds"
# Chromosomes only
awk '/^>chr_/ {print; getline seq; print seq}' "${OUTDIR}/${ACCESSION}_corrected.fa" > "${OUTDIR}/${ACCESSION}_chrom.fa"

# Non-chromosomes
awk '/^>chr_/ {getline; next} {print; getline seq; print seq}' "${OUTDIR}/${ACCESSION}_corrected.fa" > "${OUTDIR}/${ACCESSION}_nonchrom.fa"
