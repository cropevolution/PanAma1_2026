#!/bin/bash
set -euo pipefail

# Usage:
# ./filter_chloro_gene_anno.sh /path/to/dir AM0####

INDIR="$1"
ACC="$2"

GFF_IN="${INDIR}/${ACC}_pltd_GFF3.gff3"
GB_IN="${INDIR}/${ACC}_pltd_GenBank.gb"

GFF_OUT="${INDIR}/${ACC}_pltd_GFF3.filtered.gff3"
GB_OUT="${INDIR}/${ACC}_pltd_GenBank.filtered.gb"

[[ -f "${GFF_IN}" ]] || { echo "Missing ${GFF_IN}" >&2; exit 1; }
[[ -f "${GB_IN}"  ]] || { echo "Missing ${GB_IN}"  >&2; exit 1; }

echo "Filtering rrn aliases and low-quality fragments for ${ACC}"

############################################
# GFF3: remove rrn# if rrn#S exists
#       remove fragments with coverage<60% AND match<60%
############################################

#Collect all rrn#S bases
rrnS_bases=$(awk -F'\t' '
$0 !~ /^#/ {
    if (match($9, /gene=rrn[0-9.]+S/)) {
        # extract rrn# base without trailing S
        base = substr($9, RSTART+5, RLENGTH-6)
        print base
    }
}
' "${GFF_IN}" | sort -u)

rrnS_array=""
for b in $rrnS_bases; do
    rrnS_array+="$b "
done

#Collect fragments to remove (coverage or match < 60)
frag_remove=$(awk -F'\t' '
$0 !~ /^#/ {
    if (match($9, /gene=([a-zA-Z0-9_-]+-fragment)/, m)) {
        fragment = m[1]
        cov=100; match_pct=100
        if (match($9, /coverage_([0-9.]+)%/, covm)) cov=covm[1]
        if (match($9, /match_([0-9.]+)%/, matchm)) match_pct=matchm[1]
        if (cov < 60 || match_pct < 60) print fragment
    }
}
' "${GFF_IN}" | sort -u)

frag_remove_array=""
for f in $frag_remove; do
    frag_remove_array+="$f "
done

#Filter the GFF
awk -F'\t' -v OFS='\t' -v rrnSlist="$rrnS_array" -v fraglist="$frag_remove_array" '
BEGIN {
    # rrn#S list
    split(rrnSlist, bases, " ")
    for (i in bases) rrnS[bases[i]] = 1

    # fragments to remove
    split(fraglist, frags, " ")
    for (i in frags) remove_fragment[frags[i]] = 1
}

# keep header
/^##/ { print; next }

{
    id_field = $9
    gene=""

    # rrn filtering
    if (match(id_field, /ID=(gene|rrna)-blatn_(rrn[0-9.]+S?)/, m)) {
        gene = m[2]
        if (gene ~ /S$/) { print; next }
        if (gene in rrnS) next
        print; next
    }

    # fragment filtering
    # check if this line belongs to a fragment to remove
    frag=""

    if (match(id_field, /gene=([a-zA-Z0-9_-]+-fragment)/, m)) frag=m[1]
    else if (match(id_field, /ID=(cds|CDS|tRNA|rRNA)-blat[0-9A-Za-z_]+_([a-zA-Z0-9_-]+-fragment)/, m)) frag=m[2]

    if (frag in remove_fragment) next

    # print everything else
    print
}
' "${GFF_IN}" > "${GFF_OUT}"

echo "Filtered GFF written to ${GFF_OUT}"

############################################
# GenBank: preserve header, filter FEATURES
# Remove rrn# if rrn#S exists
# Remove fragments with coverage<60% AND match<60%
############################################

awk -v rrnSlist="$rrnS_array" -v fraglist="$frag_remove_array" '
BEGIN {
    split(rrnSlist, bases, " ")
    for (i in bases) rrnS[bases[i]] = 1

    split(fraglist, frags, " ")
    for (i in frags) remove_fragment[frags[i]] = 1

    in_feature = 0
    feature_lines = ""
    keep_feature = 1
}

{
    # Start of feature (5 spaces + letters)
    if ($0 ~ /^[[:space:]]{5}[A-Za-z]/) {
        if (in_feature && keep_feature) printf "%s", feature_lines

        in_feature = 1
        feature_lines = $0 ORS
        keep_feature = 1
        next
    }

    if (!in_feature) { print; next }

    feature_lines = feature_lines $0 ORS

    # rrn filtering
    if ($0 ~ /^[[:space:]]{21}\/gene="rrn[0-9.]+S"/) {
        match($0, /"rrn[0-9.]+S"/)
        gene = substr($0, RSTART+1, RLENGTH-2)
        sub(/S$/, "", gene)
        hasS[gene] = 1
    } else if ($0 ~ /^[[:space:]]{21}\/gene="rrn[0-9.]+"/) {
        match($0, /"rrn[0-9.]+"/)
        gene = substr($0, RSTART+1, RLENGTH-2)
        if (gene in rrnS) keep_feature = 0
    }

    # fragment filtering
    if ($0 ~ /^[[:space:]]{21}\/gene=".*-fragment"/) {
        match($0, /"([a-zA-Z0-9_-]+-fragment)"/, m)
        frag = m[1]
        if (frag in remove_fragment) keep_feature = 0
    }

    if ($0 ~ /^[[:space:]]{21}\/note=/) {
        if (match($0, /coverage_([0-9.]+)%.*match_([0-9.]+)%/, cm)) {
            cov = cm[1]+0
            match_pct = cm[2]+0
            if (cov < 60 || match_pct < 60) keep_feature = 0
        }
    }
}

END {
    if (in_feature && keep_feature) printf "%s", feature_lines
}
' "${GB_IN}" > "${GB_OUT}"

echo "Filtered GenBank written to ${GB_OUT}"
echo "Done."
echo "  GFF: ${GFF_OUT}"
echo "  GB : ${GB_OUT}"
