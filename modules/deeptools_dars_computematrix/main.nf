#!/usr/bin/env nextflow

process COMPUTE_MATRIX_DARS {
    label 'process_high'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/deeptools/${cell_type}", mode: 'copy'
    
    input:
    tuple val(cell_type), path(dars_bed), path(bigwigs)
    path(gtf)
    
    output:
    tuple val(cell_type), path("${cell_type}_DAR_matrix.gz"), emit: matrix
    
    script:
    """
    # Separate and sort bigWigs
    # WT files first
    WT_BWS=\$(ls ${bigwigs} | grep 'WT' | sort)
    KO_BWS=\$(ls ${bigwigs} | grep 'KO' | sort)
    
    # Combine in order: WT then KO
    ALL_BWS="\$WT_BWS \$KO_BWS"

    # Separate DARs by direction (gain vs loss)
    awk '\$5 > 0' ${dars_bed} > ${cell_type}_gain.bed
    awk '\$5 < 0' ${dars_bed} > ${cell_type}_loss.bed
    
    # Compute matrix for both groups
    computeMatrix reference-point \
        --referencePoint TSS \
        -b 1500 -a 1500 \
        -R ${cell_type}_gain.bed ${cell_type}_loss.bed \
        -S ${bigwigs} \
        --skipZeros \
        --numberOfProcessors ${task.cpus} \
        -o ${cell_type}_DAR_matrix.gz
    """
}

process PLOT_HEATMAP_DARS {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/deeptools/${cell_type}", mode: 'copy'
    
    input:
    tuple val(cell_type), path(matrix)
    
    output:
    path("${cell_type}_DAR_heatmap.png")
    
    script:
    """
    if [ -s ${matrix} ]; then
        plotHeatmap \
            -m ${matrix} \
            -out ${cell_type}_DAR_heatmap.png \
            --colorMap RdBu_r \
            --whatToShow 'plot, heatmap and colorbar' \
            --plotTitle '${cell_type}' \
            --refPointLabel 'TSS' \
            --regionsLabel 'Gain' 'Loss' \
            --samplesLabel 'WT_1' 'WT_2' 'KO_1' 'KO_2' \
            --zMin 0 \
            --zMax 40 \
            --plotHeight 3 \
            --heatmapHeight 20 \
            --dpi 300
    """
}