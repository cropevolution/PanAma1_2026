#Scripts to assemble and annotate the genome for Amaranthus caudatus accession PI 642741.
#Files are named based on Stetter Lab seed line AM00588 which was sequenced for this accession.

bam2fastq.sh - Convert HiFi reads from BAM to FASTQ format
nanoplot.sh - QC of HiFi reads
nanoqc.sh - QC of HiFi reads 
hifiasm.sh - Assemble nuclear genome
oatk.sh - Assemble organellar genomes (chloroplast and mitochondria)
filter_organelles.sh - Remove partially assembled organellar genome fragments from the nuclear assembly
ragtag.sh - Scaffold nuclear assembly against reference genome
inspector.sh - Correct nuclear assembly for common assembly errors
tidk_initial.sh - Evaluate where telomeric repeats and contig breaks are in nuclear assembly
correct_assembly_manually.sh - Manual curation of nuclear assembly based on TIDK output, no correction needed so order of scaffolds and contigs organized and file named to match other assemblies
edta.sh - Annotate TEs and other repetitive elements, softmask assembly, run assembly evaluation with LAI
helixer.sh - Annotate genes
filter_gene_annotation.sh - Filter gene annotation to remove any without valid start/stop codon
centier.sh - Annotate centromere

busco_prot.sh - Run BUSCO in proteome mode to evaluate assembly completeness
merqury.sh - Run Meryl and Merqury to assess assembly completeness and accuracy
tidk_final.sh - Run TIDK to identify telomeres and contig breaks in final assembly
