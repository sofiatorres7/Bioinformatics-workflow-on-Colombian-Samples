#!/usr/bin/env bash
# Shebang compatible con bash y zsh 

# ================================
# CONFIGURACIÓN DE CANALES Y ENTORNO
# Se tienen los paquetes por default, los de bioconda y los de conda-forge que permiten mantenerse actualizados 
# El entorno que yo cree para mi caso se llama bioinfo_env y esta dentro de mi carpeta Tesis

# ================================
conda config --add channels defaults
conda config --add channels bioconda
conda config --add channels conda-forge

# Crear entorno conda
conda create -n bioinfo_env -y python=3.10
# Activar entorno (requiere conda init zsh si usas zsh)
conda activate bioinfo_env

# ================================
# INSTALACIÓN DE DEPENDENCIAS
# ================================
# Java para FastQC
conda install -y -c conda-forge openjdk

# Herramientas de trimming y QC
conda install -y -c bioconda cutadapt
conda install -y -c bioconda trim-galore
conda install -y -c bioconda fastp
conda install -y -c bioconda fastqc

# Herramientas de alineamiento y procesamiento
conda install -y -c bioconda bwa
conda install -y -c bioconda samtools
conda install -y -c bioconda picard
conda install -y -c bioconda gatk4

# Docker (solo Linux, en macOS usar Docker Desktop)
# En Mac se hace la busqueda por internet y se instala la APP Docker Desktop
# sudo apt-get update
# sudo apt-get install -y docker.io
# sudo systemctl enable --now docker

# Imagen de Strelka
# docker pull quay.io/biocontainers/strelka:2.9.10--py27h7d7f7ad_3

echo "=== Instalación completada ==="

# ================================
# CHECKLIST DE VERIFICACIÓN
# ================================
echo "=== Verificación de herramientas ==="

# Dependencias básicas
echo "Python:"; python --version
echo "Java:"; java -version

# QC y trimming
echo "Cutadapt:"; cutadapt --version
echo "TrimGalore:"; trim_galore --version
echo "Fastp:"; fastp --version
echo "FastQC:"; fastqc --version

# Alineamiento y procesamiento
echo "BWA:"; bwa 2>&1 | head -n 1
echo "Samtools:"; samtools --version | head -n 1
echo "Picard:"; picard -h | head -n 1
echo "GATK:"; gatk --version

# Docker y Strelka
echo "Docker:"; docker --version
echo "Strelka:"; docker images | grep strelka || echo "Strelka no encontrada"

echo "=== Checklist completado ==="
