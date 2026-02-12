#!/bin/bash

# Input files
COG_FILE="cog_preterm.txt"
LABEL_FILE="whereami_labeled_output.txt"
OUTPUT_FILE="cog_preterm_labled.txt"

# Start fresh
> "$OUTPUT_FILE"

# Read node numbers from cog.txt
while read -r node edge; do
    # Extract block for current node
    block=$(awk -v n="===== Node $node:" '
        $0 ~ n {flag=1; print; next}
        /^=====/ && flag {exit}
        flag {print}
    ' "$LABEL_FILE")

    # Extract Glasser HCP label
    glasser_label=$(echo "$block" | awk '
        $0 ~ /Atlas MNI_Glasser_HCP_v1.0:/ {getline; print $3}
    ')

    # Extract CA_ML label
    ca_ml_label=$(echo "$block" | awk '
        $0 ~ /Atlas CA_ML_18_MNI:/ {getline; print $3}
    ')

    # If not found, fill with "NA"
    [[ -z $glasser_label ]] && glasser_label="NA"
    [[ -z $ca_ml_label ]] && ca_ml_label="NA"

    # Output format: node edge Glasser_Label CA_ML_Label
    echo -e "$node\t$edge\t$glasser_label\t$ca_ml_label" >> "$OUTPUT_FILE"
done < "$COG_FILE"
