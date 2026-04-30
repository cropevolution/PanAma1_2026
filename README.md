# PanAma1_2026
Scripts used in "The grain amaranth pangenome reveals domestication-associated changes in diversity and function of structural variation" (https://doi.org/10.64898/2026.01.08.698315)

## Script Organization
Scripts for assembling and genomes are in genome_assembly_scripts (along with assembly assessment scripts), while scripts for other analyses (synteny, structural variation, gene presence/absence, orthologous genes, etc) are found in other_analysis_scripts. All bash scripts were run on the University of Cologne's high-performance computing cluster RAMSES, while Rmd files were created and run in RStudio running R v4.3.1.

All files, scripts, and directories are named based on the Stetter Lab internal accession numbers that track individual seeds. The corresponding USDA GRIN accession numbers are:
  - AM01113 = PI 511754
  - AM01080 = PI 643036
  - AM01297 = PI 643058
  - AM00588 = PI 642741
  - AM00359 = PI 490466

### Genome Assembly
Scripts to assemble and assess grain amaranth genomes.

#### Assembly scripts (run in order):
  1. bam2fastq.sh - Convert HiFi reads from BAM to FASTQ format
  2. nanoplot.sh + nanoqc.sh - QC of HiFi reads
  3. hifiasm.sh - Assemble nuclear genome
  4. oatk.sh - Assemble organellar genomes (chloroplast and mitochondria)
  5. filter_organelles.sh - Remove partially assembled organellar genome fragments from the nuclear assembly
  6. ragtag.sh - Scaffold nuclear assembly against reference genome
  7. inspector.sh - Correct nuclear assembly for common assembly errors
  8. tidk_initial.sh - Evaluate where telomeric repeats and contig breaks are in nuclear assembly
  9. correct_assembly_manually.sh - Manual curation of nuclear assembly based on TIDK output, flip contigs so telomere is at end of chromosome
  10. edta.sh - Annotate TEs and other repetitive elements, softmask assembly, run assembly evaluation with LAI
  11. helixer.sh - Annotate genes
  12. filter_gene_annotation.sh - Filter gene annotation to remove any without valid start/stop codon
  13. centier.sh - Annotate centromere

#### Assembly assessment scripts:
  - busco_prot.sh - Run BUSCO in proteome mode to evaluate assembly completeness
  - merqury.sh - Run Meryl and Merqury to assess assembly completeness and accuracy
  - tidk_final.sh - Run TIDK to identify telomeres and contig breaks in final assembly

### Other analyses

#### sample_context
Scripts to plot map of origin of grain amaranth accessions and PCA of whole-genome-sequencing data of grain amaranth accessions, with five accessions sequenced and assembled in this study highlighted.
  - plot_map.Rmd - plot map of accessions
  - plot_pca.Rmd - plot pca of accessions

#### assess_reference
Scripts to assess the hypochondriacus v3 reference genome to compare new assemblies to.

#### genomic_landscape
Scripts to visualize gene and TE distribution and location of telomeres, centromeres, and contig borders in the grain amaranth genome assemblies.

#### synteny
Scripts to assess synteny between grain amaranth assemblies.

#### sv_analysis
Scripts to call and assess structural variants in each assembly.

#### gene_analysis
Scripts to identify orthologous genes and compare across assemblies.

#### mapping_pop
Scripts to identify and assess QTLs for flowering time in _A. hypochondriacus_ mapping population.



