#!/bin/bash

# Output file
output_file="sample_basenames.txt"

# Temporary file to hold intermediate sample IDs
temp_file=$(mktemp)

# Clear the temporary file if it exists
> "$temp_file"

# Loop over all fastq.gz files
for file in *.fastq.gz; do
  # Check if any files match the pattern (avoid literal string if no match)
  [[ -e "$file" ]] || continue

  # Extract sample ID before '_combined' in filename
  sample_id=$(echo "$file" | sed -E 's/^([A-Za-z0-9_]+)_combined.*/\1/')

  # Append extracted sample ID to the temp file
  echo "$sample_id" >> "$temp_file"
done

# Remove duplicates preserving the original order, save to output file
awk '!seen[$0]++' "$temp_file" > "$output_file"

# Remove temp file
rm "$temp_file"

echo "Unique sample basenames saved to $output_file"
