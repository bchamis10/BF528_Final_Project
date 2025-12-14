#!/usr/bin/env nextflow

process DOWNLOAD_SRA {
    label 'process_high'
    container 'ghcr.io/bf528/sratools:latest'
    publishDir "${params.refdir}/reads", mode: "copy"

    input:
    tuple val(sample), val(srr)

    output:
    tuple val(sample), path("${sample}.fastq.gz")

    script:
    """
    # download data
    fasterq-dump $srr --threads $task.cpus 
    # Rename to sample name
    mv ${srr}.fastq ${sample}.fastq
    
    # Compress
    gzip ${sample}.fastq
    """

    stub:
    """
    touch stub_${sample}.fastq.gz
    """
}
