#!/usr/bin/env nextflow

process DOWNLOAD_REFS {
    label 'process_single'
    publishDir params.refdir, mode: "copy"

    input:
    val(genome_url)
    val(blacklist_url)
    val(chrom_sizes_url)
    val(gtf_url)

    output:
    path("mm10-genome.fa"), emit: genome
    path("mm10-blacklist.v2.bed"), emit: blacklist
    path("mm10.chrom.sizes"), emit: chrom_sizes
    path("gencode.vM25.annotation.gtf"), emit: gtf

    script:
    """
    wget -q ${genome_url}
    gunzip -c *.genome.fa.gz > mm10-genome.fa
    
    wget -q ${blacklist_url}
    gunzip mm10-blacklist.v2.bed.gz

    wget -q ${chrom_sizes_url}

    wget ${gtf_url}
    gunzip gencode.vM25.annotation.gtf.gz

    """


}