#!/usr/bin/env nextflow

process MACS2_CALLPEAKS {
    label 'process_high'
    container 'quay.io/biocontainers/macs2:2.2.9.1--py39hf95cd2a_0'
    publishDir "${params.outdir}/peaks", mode: 'copy'
    
    input:
    tuple val(sample), path(bam)
    
    output:
    tuple val(sample), path("${sample}_peaks.narrowPeak"), emit: peaks
    tuple val(sample), path("${sample}_peaks.xls"), emit: xls
    tuple val(sample), path("${sample}_summits.bed"), emit: summits
    
    script:
    """
    macs2 callpeak \
        -t ${bam} \
        -f BAM \
        -g mm \
        -n ${sample} \
        --nomodel \
        --extsize 147 \
        --keep-dup auto \
        -q 0.05 \
        --call-summits
    """
}