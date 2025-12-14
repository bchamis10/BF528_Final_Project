#!/usr/bin/env nextflow

process FILTER_BLACKLIST {
    label 'process_low'
    container 'ghcr.io/bf528/bedtools:latest'
    
    input:
    tuple val(sample), path(bam)
    path(blacklist)
    
    output:
    tuple val(sample), path("${sample}_filtered.bam"), emit: bam
    
    script:
    """
    bedtools intersect -v -abam ${bam} -b ${blacklist} > ${sample}_filtered.bam
    """
}