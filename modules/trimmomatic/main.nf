#!/usr/bin/env nextflow

process TRIM {
    label 'process_medium'
    container 'ghcr.io/bf528/trimmomatic:latest'

    input:
    tuple val(sample), path(reads)
    
    output:
    tuple val(sample), path ("${sample}_trimmed.fastq.gz"), emit: reads_trimmed
    path ("${sample}_trim.log"), emit: trim_log
    
    script:
    """
    trimmomatic SE \
    $reads \
    ${sample}_trimmed.fastq.gz \
    ILLUMINACLIP:NexteraPE-PE.fa:2:30:10 \
    LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36 \
    2> ${sample}_trim.log
    """

    stub:
    """
    touch ${sample}_trimmed.fastq.gz
    touch ${sample}_trim.log
    """
}
