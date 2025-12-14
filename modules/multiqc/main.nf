#!/usr/bin/env nextflow

process MULTIQC {
    label 'process_low'
    container 'ghcr.io/bf528/multiqc:latest'
    publishDir params.outdir, mode: "copy"

    input:
    path multiqc_input

    output:
    path '*html'

    script:
    """
    multiqc ${multiqc_input.join(' ')} -f
    """

    stub:
    """
    touch multiqc_report.html
    """
}