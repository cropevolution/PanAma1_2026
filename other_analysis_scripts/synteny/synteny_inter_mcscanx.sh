#!/bin/bash -l
#SBATCH --account=AG-Stetter
#SBATCH -D /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome
#SBATCH -o runs/panama1/logs/mcscanx.out
#SBATCH -e runs/panama1/logs/mcscanx.err
#SBATCH -J mcscanx_panama1
#SBATCH -t 00:05:00
#SBATCH --mem=1g
#SBATCH --cpus-per-task=32
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eludwig2@uni-koeln.de

###########################

# Move to working directory with all input files
cd runs/panama1/synteny/mcscanx

# Loop over all .bed files and run MCScanX if the matching .blast exists
for bed in *.gff; do
    base="${bed%.gff}"
    blast="${base}.blast"

    if [[ -f "$blast" ]]; then
        echo "Running MCScanX on ${base}..."
        MCScanX -s 50 -k 25 -e 1e-50 "${base}"
        echo "Finished ${base}"
    else
        echo "Warning: no .blast file found for ${base}, skipping."
    fi
done
