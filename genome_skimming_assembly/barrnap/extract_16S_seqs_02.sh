#!/bin/bash

# Set input and output directories
indir="/scratch/public/genomics/toths/biocode_fish_genome_skimming/megahit_barrnap_output"
outdir="$indir/biocode_fish_barrnap_16S"

mkdir -p "$outdir"

# Create a log file with timestamp
logfile="$outdir/extract_16S_$(date +'%Y%m%d_%H%M%S').log"

# Function to prepend timestamp to each log line
log() {
    while IFS= read -r line; do
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] $line"
    done
}

# Redirect stdout and stderr through the log function and tee to console and logfile
exec > >(log | tee -a "$logfile") 2>&1

echo "Starting 16S extraction script"
echo "Input directory: $indir"
echo "Output directory: $outdir"
echo "Log file: $logfile"
echo ""

# Loop through all fasta files in the input directory
for fasta in "$indir"/*.fasta; do
    base=$(basename "$fasta" .fasta)
    subdir="$outdir/$base"
    mkdir -p "$subdir"
    outfile="$subdir/${base}_16S.fasta"
    
    echo "Processing file: $fasta"
    echo "Output folder: $subdir"
    echo "Output file: $outfile"
    
    # Extract sequences with headers starting with >16S_
    awk '/^>16S_/{f=1} /^>/&&!/^>16S_/{f=0} f' "$fasta" > "$outfile"
    
    # Check if output file is non-empty
    if [[ -s "$outfile" ]]; then
        echo "Extraction successful: $(wc -l < "$outfile") lines written"
    else
        echo "Warning: No 16S sequences found in $fasta"
        rm -f "$outfile"  # Remove empty output file
    fi
    
    echo ""
done

echo "16S extraction script completed."

