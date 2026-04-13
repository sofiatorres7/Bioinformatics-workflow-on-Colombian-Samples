
# Configuración del workflow germinal
configureStrelkaGermlineWorkflow.py \
  --bam /data/0.4_BAM/aligned.sorted.bam \
  --referenceFasta /data/referencias/Homo_sapiens.GRCh38.dna.primary_assembly.fa \
  --runDir /data/0.5_strelka_run

# Ejecución del workflow
python /data/0.5_strelka_run/runWorkflow.py -m local -j 8

#Salir del docker 

# bcftolls para ver la info 