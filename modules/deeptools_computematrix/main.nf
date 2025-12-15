#!/usr/bin/env nextflow

process COMPUTEMATRIX {
    label 'process_high'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/TSS", mode: "copy"

    input:
    path(gtf)
    path(bw)

    output:
    path("matrix.gz"), emit: matrix

    script:
    """
    computeMatrix reference-point \
        --referencePoint TSS \
        -b 2000 -a 2000 \
        -R ${gtf} \
        -S ${bw} \
        --skipZeros \
        --numberOfProcessors ${task.cpus} \
        -o matrix.gz
    """

    stub:
    """
    touch matrix.gz
    """
}