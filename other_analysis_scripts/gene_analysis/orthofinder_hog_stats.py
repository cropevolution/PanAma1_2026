#!/usr/bin/env python3

import sys
import csv
from pathlib import Path
from collections import Counter
from statistics import mean, median

# ==================
# Parse arguments
# ==================
if len(sys.argv) != 2:
    sys.exit("Usage: orthofinder_hog_stats.py /path/to/N#.tsv")

input_path = Path(sys.argv[1]).resolve()

if not input_path.exists():
    sys.exit(f"ERROR: File not found: {input_path}")

node_name = input_path.stem          # e.g. N1, N2, N3
base_dir = input_path.parent
out_dir = (base_dir / ".." / "Comparative_Genomics_Statistics").resolve()
out_dir.mkdir(parents=True, exist_ok=True)

out_overall = out_dir / f"Statistics_{node_name}.tsv"

# ==================
# Load TSV
# ==================
with input_path.open() as fh:
    reader = csv.DictReader(fh, delimiter="\t")
    rows = list(reader)
    fieldnames = reader.fieldnames

meta_cols = {"HOG", "OG", "Gene Tree Parent Clade"}
candidate_species_cols = [c for c in fieldnames if c not in meta_cols]

# ==================
# Helper
# ==================
def split_genes(cell):
    if cell is None or cell.strip() == "":
        return []
    return [g.strip() for g in cell.split(",")]

# ==================
# Detect and drop empty (outgroup) columns
# ==================
species_cols = []
for col in candidate_species_cols:
    has_genes = any(split_genes(row.get(col)) for row in rows)
    if has_genes:
        species_cols.append(col)

if not species_cols:
    sys.exit("ERROR: No species columns with genes found.")

n_species = len(species_cols)
n_hogs = len(rows)

# ==================
# Parse gene lists
# ==================
gene_lists = []
genes_per_species = []
total_genes_per_hog = []
species_presence = []

for row in rows:
    hog_gene_lists = {}
    hog_gene_counts = {}

    for sp in species_cols:
        genes = split_genes(row.get(sp))
        hog_gene_lists[sp] = genes
        hog_gene_counts[sp] = len(genes)

    gene_lists.append(hog_gene_lists)
    genes_per_species.append(hog_gene_counts)

    total = sum(hog_gene_counts.values())
    present = sum(1 for v in hog_gene_counts.values() if v > 0)

    total_genes_per_hog.append(total)
    species_presence.append(present)

# ==================
# Global gene set
# ==================
all_genes = set()
for hog in gene_lists:
    for genes in hog.values():
        all_genes.update(genes)

total_genes = len(all_genes)

# ==================
# Species-specific HOGs
# ==================
species_specific_hogs = [i for i, sp in enumerate(species_presence) if sp == 1]

n_species_specific_hogs = len(species_specific_hogs)
genes_in_species_specific = sum(total_genes_per_hog[i] for i in species_specific_hogs)
pct_genes_species_specific = 100 * genes_in_species_specific / total_genes if total_genes else 0

# ==================
# Single-copy & all-species HOGs
# ==================
n_single_copy_hogs = 0
n_all_species_hogs = 0
for hog_counts, sp_count in zip(genes_per_species, species_presence):
    if all(v == 1 for v in hog_counts.values()):
        n_single_copy_hogs += 1
    if sp_count == n_species:
        n_all_species_hogs += 1

# ==================
# Mean / median sizes
# ==================
mean_size = mean(total_genes_per_hog)
median_size = median(total_genes_per_hog)

# ==================
# G50 / O50
# ==================
def g50_o50(sizes):
    sizes_sorted = sorted(sizes, reverse=True)
    total = sum(sizes_sorted)
    cumulative = 0
    for i, s in enumerate(sizes_sorted):
        cumulative += s
        if cumulative >= total / 2:
            return s, i + 1

g50, o50 = g50_o50(total_genes_per_hog)

# ==================
# Species count distribution
# ==================
species_count_dist = Counter(species_presence)

# Total genes per species-count HOG
genes_per_species_count = Counter()
for sp_count, total_genes_hog in zip(species_presence, total_genes_per_hog):
    genes_per_species_count[sp_count] += total_genes_hog


# ==================
# Average genes per-species in orthogroup
# ==================
avg_genes_per_species_dist = Counter()
genes_per_category = Counter()

bins_order = [
    "<1", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10",
    "11-15", "16-20", "21-50", "51-100", "101-150", "151-200",
    "201-500", "501-1000", "1001+"
]

for i, total_genes_hog in enumerate(total_genes_per_hog):
    sp_count = species_presence[i]
    if sp_count == 0:
        avg = "<1"
    else:
        avg_val = total_genes_hog / sp_count
        if avg_val < 1:
            avg = "<1"
        elif avg_val > 1000:
            avg = "1001+"
        elif avg_val > 500:
            avg = "501-1000"
        elif avg_val > 200:
            avg = "201-500"
        elif avg_val > 150:
            avg = "151-200"
        elif avg_val > 100:
            avg = "101-150"
        elif avg_val > 50:
            avg = "51-100"
        elif avg_val > 20:
            avg = "21-50"
        elif avg_val > 15:
            avg = "16-20"
        elif avg_val > 10:
            avg = "11-15"
        elif avg_val > 0:
            avg = str(int(avg_val))
        else:
            avg = "<1"

    avg_genes_per_species_dist[avg] += 1
    genes_per_category[avg] += total_genes_hog

# ==================
# Write Statistics_N*.tsv
# ==================
with out_overall.open("w", newline="") as fh:
    writer = csv.writer(fh, delimiter="\t")

    # --- Basic stats ---
    writer.writerow(["Statistic", "Value"])
    overall_stats = [
        ("Number of species", n_species),
        ("Number of genes", total_genes),
        ("Number of genes in orthogroups", total_genes),
        ("Number of unassigned genes", 0),
        ("Percentage of genes in orthogroups", 100.0),
        ("Percentage of unassigned genes", 0.0),
        ("Number of orthogroups (HOGs)", n_hogs),
        ("Number of species-specific orthogroups (within node)", n_species_specific_hogs),
        ("Number of genes in species-specific orthogroups", genes_in_species_specific),
        ("Percentage of genes in species-specific orthogroups", round(pct_genes_species_specific, 2)),
        ("Mean orthogroup size", round(mean_size, 2)),
        ("Median orthogroup size", median_size),
        ("G50 (all genes)", g50),
        ("O50 (all genes)", o50),
        ("Number of orthogroups with all species present", n_all_species_hogs),
        ("Number of single-copy orthogroups", n_single_copy_hogs),
        ("Orthogroups file", str(input_path)),
    ]
    writer.writerows(overall_stats)

    # --- Spacer ---
    writer.writerow([])
    writer.writerow(["Average number of genes per-species in orthogroup", "Number of orthogroups", "Number of genes", "Percentage of orthogroups", "Percentage of genes"])
    total_hogs = n_hogs
    total_genes_all = total_genes
    for b in bins_order:
        count_hogs = avg_genes_per_species_dist.get(b, 0)
        count_genes = genes_per_category.get(b, 0)
        pct_hogs = round(100 * count_hogs / total_hogs, 1) if total_hogs else 0
        pct_genes = round(100 * count_genes / total_genes_all, 1) if total_genes_all else 0
        writer.writerow([b, count_hogs, count_genes, pct_hogs, pct_genes])

    # --- Spacer ---
    writer.writerow([])
    writer.writerow(["Number of species in orthogroup", "Number of orthogroups", "Number of genes"])
    for i in range(1, n_species+1):
        writer.writerow([i, species_count_dist.get(i, 0), genes_per_species_count.get(i, 0)])

# ==================
# Console summary
# ==================
print(f"Input file: {input_path}")
print(f"Node: {node_name}")
print(f"Output directory: {out_dir}")
print(f"Wrote: {out_overall.name}")
print(f"Species used (excluding empty/outgroup): {n_species}")
print(f"HOGs: {n_hogs}")
print(f"Genes: {total_genes}")
print(f"Single-copy HOGs: {n_single_copy_hogs}")
print(f"All-species HOGs: {n_all_species_hogs}")
