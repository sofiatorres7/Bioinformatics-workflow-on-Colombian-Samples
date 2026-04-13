#!/usr/bin/env bash
# Compatible con bash y zsh

# Uso: ./preprocesamiento.sh sample_R1.fastq sample_R2.fastq reference.fasta
# Ejemplo: ./preprocesamiento.sh data/0.0_raw_data/sample_R1.fastq data/0.0_raw_data/sample_R2.fastq data/referencias/GRCh38.fa

# Verificar parámetros
if [ "$#" -ne 4 ]; then
    echo "Uso: $0 <R1.fastq> <R2.fastq> <reference.fasta> <num_threads>"
    exit 1
fi

R1=$1
R2=$2
REF=$3
THREADS=$4

# Detectar nombre base de R1 y R2 eliminando .fastq, .fastq.gz, .fq o .fq.gz
BASE_R1=$(basename "$R1")
BASE_R1=${BASE_R1%.fastq}
BASE_R1=${BASE_R1%.fastq.gz}
BASE_R1=${BASE_R1%.fq}
BASE_R1=${BASE_R1%.fq.gz}

BASE_R2=$(basename "$R2")
BASE_R2=${BASE_R2%.fastq}
BASE_R2=${BASE_R2%.fastq.gz}
BASE_R2=${BASE_R2%.fq}
BASE_R2=${BASE_R2%.fq.gz}

# Extraer prefijo común (ejemplo: "sample" de sample_R1 y sample_R2)
# Utiliza el editor de flujo sed para encontrar el prefijo común entre BASE_R1 y BASE_R2
REFNAME=$(printf "%s\n%s\n" "$BASE_R1" "$BASE_R2" | sed -e 'N;s/^\(.*\).*\n\1.*$/\1/')

# Definir nombres de salida con sufijo del FASTA
CLEAN_R1="${BASE_R1}_val_1_${REFNAME}.fq"
CLEAN_R2="${BASE_R2}_val_2_${REFNAME}.fq"
SAM="aligned_${REFNAME}.sam"
BAM="aligned_${REFNAME}.bam"
SORTED="aligned_${REFNAME}.sorted.bam"


# Archivo de log
LOGFILE="preproc.log"

# Función para registrar inicio/fin y tiempo
run_with_log() {
    local cmd="$1"
    local name="$2"
    echo ">>> $name iniciado: $(date)" >> $LOGFILE
    { time eval "$cmd"; } >> $LOGFILE 2>&1
    echo ">>> $name finalizado: $(date)" >> $LOGFILE
    echo "----------------------------" >> $LOGFILE
}

# Guardar tiempo de inicio total
START_TIME=$(date +%s)
echo "=== Inicio del pipeline: $(date) ===" >> $LOGFILE
echo "Usando $THREADS núcleos de procesamiento" >> $LOGFILE
echo "Referencia utilizada: $REFNAME" >> $LOGFILE

# Paso 1: Remoción de adaptadores con TrimGalore (paired-end) y verificación de calidad con FastQC
echo "=== Paso 1: Remoción de adaptadores con TrimGalore (paired-end) ===" 
run_with_log trim_galore --paired --fastqc -o . $R1 $R2

# El paso dos de indexación de referencia con BWA se puede omitir si el índice ya está creado, lo cual es común en análisis repetidos. Si el índice no existe, se generará automáticamente durante el primer alineamiento. Por lo tanto, se puede comentar esta sección para acelerar el proceso en ejecuciones posteriores.
#echo "=== Paso 2: Indexar referencia ===" 
#run_with_log bwa index $REF 

# Paso 3: Alineamiento con BWA (paired-end)
echo "=== Paso 3: Alineamiento con BWA (paired-end) ===" 
run_with_log "bwa mem -t $THREADS $REF $CLEAN_R1 $CLEAN_R2 > $SAM" "Alineamiento BWA"

# Paso 4: Convertir SAM a BAM
echo "=== Paso 4: Convertir SAM a BAM ===" 
run_with_log "samtools view -@ $THREADS -S -b $SAM > $BAM" "Convertir SAM a BAM"

# Paso 5: Ordenar BAM
echo "=== Paso 5: Ordenar BAM ===" 
run_with_log "samtools sort -@ $THREADS $BAM -o $SORTED" "Ordenar BAM"

# Paso 6: Indexar BAM
echo "=== Paso 6: Indexar BAM ===" 
run_with_log "samtools index -@ $THREADS $SORTED" "Indexar BAM"

# Guardar tiempo de fin total
END_TIME=$(date +%s)
TOTAL_TIME=$((END_TIME - START_TIME))

# Convertir a minutos y segundos
MINUTES=$((TOTAL_TIME / 60))
SECONDS=$((TOTAL_TIME % 60))

echo "=== Fin del pipeline: $(date) ===" >> $LOGFILE
echo "Tiempo total del pipeline: ${MINUTES} min ${SECONDS} seg" >> $LOGFILE
echo "Archivos generados:" >> $LOGFILE
echo " - $CLEAN_R1" >> $LOGFILE
echo " - $CLEAN_R2" >> $LOGFILE
echo " - $SAM" >> $LOGFILE
echo " - $SORTED" >> $LOGFILE
echo " - $SORTED.bai" >> $LOGFILE
echo "============================" >> $LOGFILE

# Mensaje final en pantalla
echo "Pipeline completado. Archivos finales:" 
echo " - $CLEAN_R1 y $CLEAN_R2 (FASTQ limpios generados por TrimGalore)" 
echo " - $SAM (SAM con alineamientos)" 
echo " - $SORTED (BAM ordenado)" 
echo " - $SORTED.bai (índice del BAM)"
echo "Log disponible en: $LOGFILE"


## AUN ME QUEDA PENDIENTE QUE FUNCIONE PARA VARIAS MUESTRAS A LA VEZ
## PARA ESO DEBERÍA USAR UN BUCLE FOR Y PROCESAR CADA PAR DE FASTQ EN CADA ITERACIÓN
## GENERANDO NOMBRES DE SALIDA ÚNICOS PARA CADA MUESTRA. 

## ME HACE FALTA ELIMINAR EL SAM DE CADA ARCHIVO PARA AHORRAR ESPACIO, YA QUE SOLO ME INTERESA EL BAM ORDENADO.
## PERO NECESITO VERIFICAR QUE EL BAM ORDENADO SE HAYA GENERADO CORRECTAMENTE ANTES DE ELIMINAR EL SAM, PARA EVITAR PERDER DATOS EN CASO DE ERROR.
## PODRÍA AGREGAR UNA VERIFICACIÓN DE EXISTENCIA Y TAMAÑO DEL ARCHIVO BAM ANTES DE BORRAR EL SAM.

#J