#!/usr/bin/env nextflow

include {DOWNLOAD_SRA} from './modules/downloadSRA'
include {FASTQC} from './modules/fastqc'
include {TRIM} from './modules/trimmomatic'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {BOWTIE2_BUILD} from './modules/bowtie2_index'
include {DOWNLOAD_REFS} from './modules/download_refs'
include {SAMTOOLS_FLAGSTAT} from './modules/samtools_flagstat'
include {MULTIQC} from './modules/multiqc'
include {SAMTOOLS_SORT} from './modules/samtools_sort'
include {SAMTOOLS_IDX} from './modules/samtools_idx'
include {FILTER_BLACKLIST} from './modules/filter_blacklist'
include {FILTER_MITO} from './modules/filter_mito'
include {MACS2_CALLPEAKS} from './modules/macs2_callpeaks'
include {BAMCOVERAGE} from './modules/deeptools_bamcoverage'
include {COMPUTEMATRIX} from './modules/deeptools_computematrix'
include {PLOTPROFILE} from './modules/deeptools_plotprofile'
include {MULTIBWSUMMARY} from './modules/deeptools_multibwsummary'
include {PLOTCORRELATION} from './modules/deeptools_plotcorrelation'
include {FRIP_COUNT} from './modules/bedtools_fripcount'

workflow {

    // create read channel with sample name and SRR ID
    Channel.fromPath(params.samplesheet)
    .splitCsv( header: true )
    .map{ row -> tuple(row.sample, row.srr) }
    .set { srr_ch }

    // download fastq files from GEO
    reads_ch = DOWNLOAD_SRA(srr_ch)

    // run fastqc on reads and trim adapters
    FASTQC(reads_ch)
    TRIM(reads_ch)

    DOWNLOAD_REFS(params.genome_url, params.blacklist_url, params.chrom_sizes_url, params.gtf_url)
    
    // build reference genome index and align reads
    BOWTIE2_BUILD(DOWNLOAD_REFS.out.genome)
    BOWTIE2_ALIGN(TRIM.out.reads_trimmed,BOWTIE2_BUILD.out.index, BOWTIE2_BUILD.out.name)

    // get alignment statistics
    SAMTOOLS_FLAGSTAT(BOWTIE2_ALIGN.out.bam)

    // sort the aligned reads
    SAMTOOLS_SORT(BOWTIE2_ALIGN.out.bam)

    // remove blacklisted regions and mitochondrial DNA
    FILTER_BLACKLIST(SAMTOOLS_SORT.out.sorted,DOWNLOAD_REFS.out.blacklist)
    FILTER_MITO(FILTER_BLACKLIST.out.bam)

    // index the filtered reads
    SAMTOOLS_IDX(FILTER_MITO.out.bam)    

    // create bigWigs for coverage analysis
    BAMCOVERAGE(SAMTOOLS_IDX.out)

    // perform peak calling with macs3
    MACS2_CALLPEAKS(FILTER_MITO.out)

    // collect bigWigs for bw analysis
    bw_all_ch = BAMCOVERAGE.out
        .map{ sample, bw -> bw }
        .collect()

    // collect bams with peaks for FRiP scoring
    bams_with_peaks = FILTER_MITO.out.join(MACS2_CALLPEAKS.out.peaks)
    FRIP_COUNT(bams_with_peaks)

    // run deeptools utilities for bigWig QC
    COMPUTEMATRIX(DOWNLOAD_REFS.out.gtf,bw_all_ch)
    PLOTPROFILE(COMPUTEMATRIX.out)

    // view correlation among bigwig tracks
    MULTIBWSUMMARY(bw_all_ch)
    PLOTCORRELATION(MULTIBWSUMMARY.out)


    // create MultiQC channel and run MultiQC
    multiqc_ch = TRIM.out.trim_log
        .mix(FASTQC.out.zip)
        .mix(SAMTOOLS_FLAGSTAT.out)
        .mix(FRIP_COUNT.out)
        .flatten()
        .collect()

    MULTIQC(multiqc_ch)


}