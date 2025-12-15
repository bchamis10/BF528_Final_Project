#!/usr/bin/env nextflow

process ANNOTATE {
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/peaks/${cell_type}", mode: "copy"

    input:
    tuple val(cell_type),path(summits)
    path(genome)
    path(gtf)

    output:
    tuple val(cell_type), path("${cell_type}_DARs_annotated.txt"), emit: annotated
    path("${cell_type}_annotation_summary.txt"), emit: summary

    script:
    """
    annotatePeaks.pl $summits $genome -gtf $gtf -cpu ${task.cpus} > ${cell_type}_DARs_annotated.txt

    annotatePeaks.pl $summits $genome -gtf ${gtf} -annStats ${cell_type}_annotation_summary.txt > /dev/null
    """

    stub:
    """
    touch ${cell_type}_DARs_annotated.txt
    touch ${cell_type}_annotation_summary.txt
    """
}



