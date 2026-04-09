#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/
#SBATCH -o runs/panama1/logs/hypov3_lai.txt
#SBATCH -e runs/panama1/logs/hypov3_lai.err
#SBATCH -J lai_hypov3
#SBATCH -t 02:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=5G
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

##########################################

# Define variables
ACCESSION="hypov3"
BASE_DIR="/projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs"
IN_DIR="${BASE_DIR}/panama1/hypov3_edta"
ASSEMBLY_NAME="Ahypochondriacus_v3.fasta"
ASSEMBLY="${IN_DIR}/${ASSEMBLY_NAME}.mod"
INTACT="${IN_DIR}/${ASSEMBLY_NAME}.mod.pass.list"
ALL="${IN_DIR}/${ASSEMBLY_NAME}.mod.out"
EDTA_SIF="/projects/sw/sif/EDTA-2.2.2-hdfd78af_1.sif"

# Check input file paths
echo "genome input: ${ASSEMBLY}"
echo "intact input: ${INTACT}"
echo "all input: ${ALL}"

cd ${IN_DIR}

# Run EDTA inside Singularity with binding
export PYTHONNOUSERSITE=1
singularity exec \
        --bind /usr/bin/which \
        --bind "${BASE_DIR}:${BASE_DIR}" \
        ${EDTA_SIF} /usr/local/bin/LAI \
        -genome ${ASSEMBLY} \
	-intact ${INTACT} \
	-all ${ALL} \
	-genome_size 500000000

