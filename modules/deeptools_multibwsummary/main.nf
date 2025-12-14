#!/usr/bin/env nextflow

process MULTIBWSUMMARY {
    label 'process_low'
    container 'ghcr.io/bf528/deeptools:latest'

    input:
    path(bw_all)

    output:
    path ('bw_all.npz')

    script:
    """
    multiBigwigSummary bins -b ${bw_all.join(' ')} -o bw_all.npz
    """

    stub:
    """
    touch bw_all.npz
    """
}