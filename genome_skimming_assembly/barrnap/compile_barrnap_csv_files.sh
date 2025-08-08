#!/bin/bash
#$ -S /bin/bash
#$ -q sThC.q
#$ -cwd
#$ -j y
#$ -N merge_files
#$ -o merge_files.log
#$ -m bea
#$ -M sctoth@ncsu.edu

set -eu

SAMPLE_LIST="/scratch/public/genomics/toths/biocode_fish_genome_skimming/sample_list_bacteria_all.txt"
MASTER_OUT="/scratch/public/genomics/toths/biocode_fish_genome_skimming/biocode_fish_barrnap/biocode_fish_barrnap_16S/filtered_16S_blast_taxonomy_no_eukaryota_with_megahit_metadata.csv"

if [ ! -s "$SAMPLE_LIST" ]; then
    echo "Sample list is empty or missing!" >&2
    exit 1
fi

# Add header (from first sample)
FIRST_SAMPLE=$(head -n 1 "$SAMPLE_LIST")
HEADER_FILE="/scratch/public/genomics/toths/biocode_fish_genome_skimming/biocode_fish_barrnap/biocode_fish_barrnap_16S/${FIRST_SAMPLE}_metadata/${FIRST_SAMPLE}_16S_blast_taxonomy_no_eukaryota_with_megahit_metadata_filtered.csv"
head -n 1 "$HEADER_FILE" > "$MASTER_OUT"

# Concatenate all files (skip header for each)
while read -r SAMPLE; do
    FILE="/scratch/public/genomics/toths/biocode_fish_genome_skimming/biocode_fish_barrnap/biocode_fish_barrnap_16S/${SAMPLE}_metadata/${SAMPLE}_16S_blast_taxonomy_no_eukaryota_with_megahit_metadata_filtered.csv"
    if [ -f "$FILE" ]; then
        echo "Merging $FILE"
        tail -n +2 "$FILE" >> "$MASTER_OUT"
    else
        echo "Warning: $FILE does not exist" >&2
    fi
done < "$SAMPLE_LIST"

echo "Merge completed at $(date)"
