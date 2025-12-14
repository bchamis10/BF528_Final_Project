#!/usr/bin/env nextflow

process PLOTPROFILE {
    label 'process_single'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/plots", mode: "copy"

    input:
    tuple val(sample), path(matrix)

    output:
    path("*.png")

    script:
    """
    plotProfile -m $matrix -o ${sample}_signal_coverage.png
    """

    stub:
    """
    touch ${sample}_signal_coverage.png
    """
}