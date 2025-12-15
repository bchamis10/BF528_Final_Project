#!/usr/bin/env nextflow

process PLOTPROFILE {
    label 'process_single'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/plots", mode: "copy"

    input:
    path(matrix)

    output:
    path("*.png")

    script:
    """
    plotProfile -m ${matrix} \
        -o TSS_profile.png \
        --perGroup \
        --plotTitle "TSS Enrichment" 
    """

    stub:
    """
    touch signal_coverage.png
    """
}