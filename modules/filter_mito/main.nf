#!/usr/bin/env nextflow

process FILTER_MITO {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/bams", mode: "copy"
    
    input:
    tuple val(sample), path(bam)
    
    output:
    tuple val(sample), path("${sample}_noMT.bam"), emit: bam
    
    script:
    """
    # Remove chrM (mitochondrial) reads
    samtools view -h ${bam} | \
        grep -v chrM | \
        samtools view -b > ${sample}_noMT.bam
    """
}