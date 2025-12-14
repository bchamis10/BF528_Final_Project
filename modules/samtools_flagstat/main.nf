#!/usr/bin/env nextflow

process SAMTOOLS_FLAGSTAT {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/flagstat", mode: "copy"
    
    input:
    tuple val(sample), path(bam)

    output:
    path ("${sample}_flagstat.txt"), emit: txt

    script:
    """
    samtools flagstat -@ $task.cpus $bam > ${sample}_flagstat.txt
    """

    stub:
    """
    touch ${sample}_flagstat.txt 
    """
}