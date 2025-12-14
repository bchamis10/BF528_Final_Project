#!/usr/bin/env nextflow

process FRIP_COUNT {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/frip", mode: "copy"

    input:
    tuple val(sample), path(bam), path(peaks)

    output:
    path("${sample}_FRiP.txt")

    script:
    """
    total_reads=\$(samtools view -c ${bam})
    reads_in_peaks=\$(samtools view -c -L ${peaks} ${bam})
    
    frip=\$(awk "BEGIN {printf \\"%.4f\\", \$reads_in_peaks / \$total_reads}")
    
    cat > ${sample}_FRiP.txt <<EOF
Sample: ${sample}
Total reads: \$total_reads
Reads in peaks: \$reads_in_peaks
FRiP score: \$frip
EOF
    """

    stub:
    """
    touch ${sample}_FRiP.txt
    """
}