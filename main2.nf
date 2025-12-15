#!/usr/bin/env nextflow

include {DOWNLOAD_REFS} from './modules/download_refs'
include {ANNOTATE} from './modules/homer_annotatepeaks'
include {FIND_MOTIFS_GENOME} from './modules/homer_findmotifsgenome'
include {COMPUTE_MATRIX_DARS} from './modules/deeptools_dars_computematrix'
include {PLOT_HEATMAP_DARS} from './modules/deeptools_dars_computematrix'

workflow {
    DOWNLOAD_REFS(params.genome_url, params.blacklist_url, params.chrom_sizes_url, params.gtf_url)

    dar_ch_cDC1 = Channel.fromPath(params.dar_bed_cDC1)
        .map { file -> 
            def cell_type = file.name.toString().replaceAll('_DARs_summits.bed', '')
            tuple(cell_type, file)
        }

    dar_ch_cDC2 = Channel.fromPath(params.dar_bed_cDC2)
        .map { file -> 
            def cell_type = file.name.toString().replaceAll('_DARs_summits.bed', '')
            tuple(cell_type, file)
        }
    
    dar_ch_all = dar_ch_cDC1.mix(dar_ch_cDC2)

    ANNOTATE(dar_ch_all,DOWNLOAD_REFS.out.genome, DOWNLOAD_REFS.out.gtf)
    FIND_MOTIFS_GENOME(dar_ch_all,DOWNLOAD_REFS.out.genome)

    // recreate figures 6A and 6B from R analysis
    // Group bigWigs and bed files by cell type
    cDC1_data = Channel.of('cDC1')
        .combine(Channel.fromPath("results/DARs/cDC1/cDC1_DARs_with_fc.bed"))
        .combine(
            Channel.fromPath("results/bw/ATAC_cDC1_*.bw")
                .collect()
                .toList()  // ← Ensure it's a list
        )
    
    cDC2_data = Channel.of('cDC2')
        .combine(Channel.fromPath("results/DARs/cDC2/cDC2_DARs_with_fc.bed"))
        .combine(
            Channel.fromPath("results/bw/ATAC_cDC2_*.bw")
                .collect()
                .toList()
        )
    
    all_dar_data = cDC1_data.mix(cDC2_data)

    // Compute matrices
    COMPUTE_MATRIX_DARS(all_dar_data, DOWNLOAD_REFS.out.gtf)
    
    // Plot heatmaps
    PLOT_HEATMAP_DARS(COMPUTE_MATRIX_DARS.out.matrix)
}