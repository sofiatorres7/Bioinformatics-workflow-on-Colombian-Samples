# Prueba GTP#!/bin/bash

# Set base directory where your F* folders are located (adjust this path)
BASE_DIR="/mnt/f/ARCHIVOS_CRUDOS"

# Go to base directory
cd "$BASE_DIR" || exit

# Loop through directories starting with 'F'
for dir in V*/; do
    # Only proceed if it's a directory and contains .fastq files
    if [[ -d "$dir" ]] && compgen -G "$dir"*.fq.gz > /dev/null; then
        echo "Running MultiQC in $dir..."

        # Run multiqc inside the directory and save output there
        multiqc "$dir" -o "$dir"

        echo "MultiQC done for $dir"
    else
        echo "Skipping $dir — not a directory or no FASTQ files."
    fi
done
