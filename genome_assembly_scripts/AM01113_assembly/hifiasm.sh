#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/AM01113_assembly/logs/hifiasm.txt
#SBATCH -e runs/AM01113_assembly/logs/hifiasm.err
#SBATCH -t 24:00:00
#SBATCH -J hifiasm_AM01113
#SBATCH --ntasks=64
#SBATCH --mem=150gb

#############################

source ~/.bashrc

# Define variables
ACCESSION="AM01113"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
TMPDIR="/scratch/eludwig2/hifiasm/${ACCESSION}"
OUTDIR="${BASEDIR}/runs/${ACCESSION}_assembly/assembly"
FASTQ="${BASEDIR}/runs/${ACCESSION}_assembly/bam2fastq/${ACCESSION}_hifi.fastq.gz"
OUTPUT="${TMPDIR}/${ACCESSION}.asm"

mkdir -p ${OUTDIR} ${TMPDIR}

# Run Hifiasm
hifiasm -o ${OUTPUT} -t 64 --telo-m CCCTAAA -i ${FASTQ}

# Copy output files to outdir
cp ${TMPDIR}/* ${OUTDIR}/

# Convert GFA to FASTA
echo "Converting GFA to FASTA"
awk '/^S/{print ">"$2;print $3}' \
    "${OUTDIR}/${ACCESSION}.asm.bp.p_ctg.gfa" \
    > "${OUTDIR}/${ACCESSION}.asm.bp.p_ctg.fa"

echo "Running assembly stats"

# load BBMap module
module load bio/BBMap/39.01-GCC-12.2.0

# Run stats.sh
stats.sh -Xmx4g \
        in="${OUTDIR}/${ACCESSION}.asm.bp.p_ctg.fa" \
	> "${BASEDIR}/runs/${ACCESSION}_assembly/assess_assembly/pre_scaffolding/assembly_stats_hifiasm.txt"
echo "Finished."
