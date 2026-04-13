#!/bin/bash

# Set base directory where your F* folders are located
BASE_DIR="/mnt/f/ARCHIVOS_CRUDOS"

# Go to base directory
cd "$BASE_DIR" || exit

# Loop through directories starting with 'F'
for dir in V*/; do
    # Check if directory contains any .fastq.gz files
    if [[ -d "$dir" ]] && compgen -G "$dir"*.fq.gz > /dev/null; then
        echo "Running FastQC in $dir..."

        # Run multiqc inside the directory and save output there
	for fq_file in "$dir"*.fq.gz ; do
	        echo " Processing file: $fq_file"
		fastqc "$fq_file" -o "$dir"
	done
        
	echo "FastQC done for $dir"
    else
        echo "Skipping $dir — not a directory or no FASTQ files."
    fi
done
