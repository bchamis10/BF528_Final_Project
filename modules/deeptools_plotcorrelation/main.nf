#!/usr/bin/env nextflow

process PLOTCORRELATION {
    label 'process_single'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/plots", mode: "copy"
    
    input:
    path(npz)

    output:
    path("correlation_plot.png")

    script:
    """
    plotCorrelation -in $npz -c spearman --skipZeros -p heatmap --plotNumbers --colorMap Spectral -o correlation_plot.png
    """

    stub:
    """
    touch correlation_plot.png
    """
}






