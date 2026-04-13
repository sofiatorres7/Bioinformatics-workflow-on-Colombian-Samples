samtools faidx Homo_sapiens.GRCh38.dna.primary_assembly.fa


## creacion ode .dict para gatk/picard 
gatk CreateSequenceDictionary \
  -R Homo_sapiens.GRCh38.dna.primary_assembly.fa \
  -O Homo_sapiens.GRCh38.dna.primary_assembly.dict
