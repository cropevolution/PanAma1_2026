#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/hypo_mapping_pop_orthofinder.txt
#SBATCH -e runs/panama1/logs/hypo_maping_pop_orthofinder.err
#SBATCH -t 2:00:00
#SBATCH -J hypo_qtl_orthofinder
#SBATCH --mem=48g
#SBATCH --cpus-per-task=32
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

########################

# Load necessary modules
module load bio/OrthoFinder/3.1.0-foss-2023a

# Set variables
DATE="Mar19"
BASEDIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome"
TMPDIR="/scratch/eludwig2/orthofinder/hypo_mapping_pop"
TMPDIR2="${TMPDIR}/primary_transcripts/OrthoFinder/Results_${DATE}"
OUTDIR="${BASEDIR}/runs/panama1/hypo_mapping_pop/orthofinder"

mkdir -p ${TMPDIR} ${OUTDIR}

# copy files to folder to run
cp runs/AM01099_assembly/annotate_genes/AM01099.genes.prot.fa ${TMPDIR}/
cp /projects/ag-stetter/reference_genomes/Ahypochondriacus/v3/annotation/Ahypochondriacus_v3.prot.fasta ${TMPDIR}/Ahypochondriacus_v3.prot.fa
cp /projects/ag-stetter/reference_genomes/beta_vulgaris/BeetSet-2.genes.1408.pep.fa ${TMPDIR}/

# move into output directory
cd ${TMPDIR}

# remove transcript variants from files (keep longest)
for f in *fa ; do python /home/eludwig2/tools/orthofinder/primary_transcript.py $f ; done

# remove previous run from same day to avoid breaking paths for output file copying
rm -r ${TMPDIR2}

# Run orthofinder
orthofinder -f "${TMPDIR}/primary_transcripts"

# Copy output
echo "Copying orthofinder results to ${OUTDIR} ..."

ortho_output=(
	"Comparative_Genomics_Statistics"
	"Phylogenetic_Hierarchical_Orthogroups"
	"Orthogroups"
	"Species_Tree"
	"Orthologues"
	"Orthogroup_Sequences"
	"Gene_Duplication_Events"
	"Resolved_Gene_Trees"
)

for f in "${ortho_output[@]}"; do
    if [ -d "${TMPDIR2}/${f}" ]; then
        echo "Copying directory: ${f}"
        cp -r "${TMPDIR2}/${f}" "${OUTDIR}/"
    else
        echo "WARNING: Missing directory: ${f}"
    fi
done

echo "Finished copying orthofinder outputs to ${OUTDIR} at $(date)"
