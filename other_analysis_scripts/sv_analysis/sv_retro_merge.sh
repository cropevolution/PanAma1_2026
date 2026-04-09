#!/bin/bash -l

module load bio/BCFtools/1.19-GCC-13.2.0

cd /projects/ag-stetter/eludwig2/arc/ludwig_stetter_amaranth_pangenome/runs/panama1/id_svs/retro

# Run SURVIVOR to merge SV VCF files
SURVIVOR merge ./svim-asm/files_to_merge.txt 1000 1 1 0 0 50 panama1_merged.vcf

# Rename samples in VCF
bcftools reheader -s rename_samples.txt -o panama1_merged.tmp.vcf panama1_merged.vcf

# Sort, compress, and index merged VCF
bcftools sort panama1_merged.tmp.vcf -o panama1_merged.vcf
bgzip panama1_merged.vcf
bcftools index panama1_merged.vcf.gz

