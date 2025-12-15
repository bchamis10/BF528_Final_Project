#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {
    label 'process_single'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/motifs", mode: "copy"

    input:
    tuple val(cell_type), path(summits)
    path(genome)

    output:
    path("*")

    script:
    """
    findMotifsGenome.pl ${summits} \
        ${genome} \
        ./ \
        -size 200 \
        -mask \
        -p ${task.cpus}
    """
    
    stub:
    """
    mkdir motifs
    """
}


