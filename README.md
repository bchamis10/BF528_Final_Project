# ATAC-seq Analysis Pipeline: HDAC1 in Dendritic Cells

**BF528 Final Project - Benjamin Chamis | Fall 2025**

---

## Publication Information

**Citation:**  
De Sá Fernandes C, Novoszel P, Gastaldi T, Krauß D, Lang M, Rica R, Kutschat AP, Holcmann M, Ellmeier W, Seruggia D, Strobl H, Sibilia M. *The histone deacetylase HDAC1 controls dendritic cell development and anti-tumor immunity.* Cell Rep. 2024 Jun 25;43(6):114308.  
DOI: [10.1016/j.celrep.2024.114308](https://doi.org/10.1016/j.celrep.2024.114308)  
PMID: [38829740](https://pubmed.ncbi.nlm.nih.gov/38829740/)

**GEO Accession:**  
- ATAC-seq: [GSE266581](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE266581)
- RNA-seq: [GSE266583](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE266583)

**Study Overview:**  
This project reproduces the ATAC-seq analysis from the paper investigating the role of HDAC1 in dendritic cell development. The analysis compares chromatin accessibility between WT and HDAC1 KO mice in two dendritic cell subtypes (cDC1 and cDC2).

---

## Project Structure

```
.
├── main.nf                          # Primary ATAC-seq pipeline
├── main2.nf                         # Secondary analysis (HOMER, visualization)
├── samplesheet.csv                  # SRA Run Numbers + samples 
├── modules/                         # Nextflow process modules
├── cDC*_peaksheet.csv               # Peak sheet with bams & peaks for DiffBind                        
├── DiffBind.Rmd                     # Differential accessibility analysis
├── RNA+ATAC_Analysis.Rmd            # Integrated ATAC/RNA analysis
├── nextflow.config                  # Pipeline configuration
├── results/                         # Output directory
│   ├── fastqc/                      # Quality control reports
│   ├── aligned/                     # Aligned BAM files
│   ├── filtered/                    # Filtered BAMs (blacklist, mitochondrial)
│   ├── peaks/                       # MACS2 peak calls
│   ├── bw/                          # BigWig coverage tracks
│   ├── DARs/                        # Differential accessibility results
│   ├── annotation/                  # HOMER peak annotations
│   ├── motifs/                      # HOMER motif enrichment
│   └── figures/                     # Final visualizations
└── refs/                            # Reference genome files
```

---

## Pipeline Overview

### **Stage 1: ATAC-seq Processing (`main.nf`)**

**Input:**  
- Raw FASTQ files from GEO (GSE266581)
- 8 samples total: cDC1 (2 WT + 2 KO), cDC2 (2 WT + 2 KO)

**Steps:**
1. **Download References** - GRCm38/mm10 genome, blacklist, GTF
2. **Quality Control** - FastQC on raw reads
3. **Alignment** - Bowtie2 with `--very-sensitive`
4. **Filtering** - Remove blacklist regions and mitochondrial reads
5. **Peak Calling** - MACS2 (`--nomodel --extsize 147 --keep-dup auto`)
6. **Coverage Tracks** - Generate normalized bigWig files
7. **QC Metrics** - FRiP score, TSS enrichment, sample correlation

**Output:**
- BAM files (aligned, filtered)
- Peak files (narrowPeak format)
- BigWig tracks (for visualization)
- QC reports

---

### **Stage 2: Differential Accessibility Analysis (R)**

**Script:** `DiffBind.Rmd`

**Analysis:**
1. **Peak Consensus** - Create consensus peak set across replicates
2. **Count Reads** - Quantify ATAC-seq signal at consensus peaks
3. **Differential Analysis** - Manual edgeR implementation (p < 0.01)
   - *Note: DiffBind has a bug with edgeR, so we use manual edgeR*
4. **Export Results** - BED files with fold changes for downstream analysis

**Key Parameters:**
- Method: edgeR with TMM normalization
- Threshold: p-value < 0.01 (not FDR-adjusted, matching paper)
- Filter: `filterByExpr()` to remove low-count peaks

**Output:**
- Differential accessible regions (DARs) per cell type
- Volcano plots, MA plots
- DAR BED files with fold changes

---

### **Stage 3: Annotation and Motif Analysis (`main2.nf`)**

**Input:**  
- DAR BED files from DiffBind analysis

**Steps:**
1. **HOMER Annotation** - Annotate peaks to nearest genes
2. **HOMER Motif Finding** - Identify enriched transcription factor motifs
3. **DeepTools Heatmaps** - Visualize ATAC signal at TSS (Gain vs Loss DARs)

**Output:**
- Annotated peak tables with gene assignments
- Motif enrichment results (HTML reports)
- TSS heatmaps (Figure 6A/6B reproduction)

---

### **Stage 4: Integrated Analysis (R)**

**Script:** `ATAC_RNA_integration_analysis.Rmd`

**Analysis:**
1. **Download RNA-seq Data** - From GEO (GSE266583)
2. **RNA Differential Expression** - DESeq2 (KO vs WT)
3. **Match ATAC to RNA** - Link DARs to gene expression changes
4. **Visualize Integration** - Scatter plots (ATAC FC vs RNA FC)

**Output:**
- ATAC vs RNA scatter plots (Figure 6C/6E reproduction)
- Gene lists with concordant/discordant changes

---

## Installation and Requirements

### **Software Requirements**

- **Nextflow** ≥ 23.04
- **Singularity** ≥ 3.8 (for containerized execution)
- **R** ≥ 4.2 with packages:
  - Bioconductor: `DiffBind`, `DESeq2`, `ChIPseeker`, `clusterProfiler`
  - CRAN: `ggplot2`, `dplyr`, `readr`, `ggrepel`, `patchwork`

### **Compute Resources**

**Recommended:**
- **CPU:** 8+ cores
- **Memory:** 32+ GB RAM
- **Storage:** 100+ GB for intermediate files

**Tested on:**
- Boston University SCC (SLURM cluster)
- Singularity containers for reproducibility

---

## Running the Pipeline

### **1. Setup**

```bash
# Clone repository
git clone <repository_url>
cd <project_directory>

# Verify Nextflow installation
nextflow -version
```

### **2. Run ATAC-seq Pipeline**

```bash
# Run main pipeline (alignment, peak calling, QC)
nextflow run main.nf -profile cluster,singularity -resume

# Expected runtime: 2-4 hours
# Output: results/aligned/, results/peaks/, results/bw/
```

**Key Parameters (edit in `nextflow.config`):**
```groovy
params {
    outdir = 'results'
    genome_url = 'http://ftp.ensembl.org/pub/release-102/fasta/mus_musculus/dna/Mus_musculus.GRCm38.dna.primary_assembly.fa.gz'
    gtf_url = 'http://ftp.ensembl.org/pub/release-102/gtf/mus_musculus/Mus_musculus.GRCm38.102.gtf.gz'
    blacklist_url = 'https://github.com/Boyle-Lab/Blacklist/raw/master/lists/mm10-blacklist.v2.bed.gz'
}
```

### **3. Run Differential Accessibility Analysis**

```bash
# Open RStudio or R
R

# In R console:
rmarkdown::render('DiffBind.Rmd')

# Expected runtime: 20-30 minutes
# Output: results/DARs/cDC1/, results/DARs/cDC2/
```

**Outputs:**
- `cDC1_DARs.csv` - All differential peaks with statistics
- `cDC1_DARs_with_fc.bed` - BED file with fold changes
- Volcano plots, MA plots

### **4. Run Annotation and Motif Analysis**

```bash
# After DiffBind creates DAR BED files
nextflow run main2.nf -profile cluster,singularity -resume

# Expected runtime: 1-2 hours
# Output: results/annotation/, results/motifs/, results/figures/
```

**Outputs:**
- HOMER annotation tables (`cDC1_DARs_annotated.txt`)
- Motif enrichment HTML reports (`homerResults.html`)
- TSS heatmaps (`cDC1_DAR_heatmap.png`)

### **5. Run Integrated ATAC/RNA Analysis**

```bash
# In R:
rmarkdown::render('ATAC_RNA_integration_analysis.Rmd')

# Expected runtime: 15-20 minutes
# Output: cDC1_ATAC_vs_RNA.png, cDC2_ATAC_vs_RNA.png
```

---

## Key Results

### **Differential Accessibility**

| Cell Type | Total DARs (p<0.01) | Paper Result | Match |
|-----------|---------------------|--------------|-------|
| cDC1      | ~3,000              | 1,863        | ⚠️ ~2x more |
| cDC2      | ~1,600              | 843          | ⚠️ ~2x more |

*Discrepancy likely due to:*
- Different peak calling parameters
- Fragment shifting (we applied +4/-5 shift)
- Filtering thresholds

### **Motif Enrichment (Expected)**

**cDC1-specific TFs:**
- PU.1 (myeloid master regulator)
- IRF8 (cDC1 development)
- BATF3 (cDC1-specific)

**cDC2-specific TFs:**
- IRF4 (cDC2 development)
- RELB (NF-κB pathway)

### **ATAC-RNA Integration**

Genes with concordant changes (both ATAC and RNA increased/decreased) represent direct transcriptional effects of HDAC1 loss.

---

## Visualization Outputs

### **Figure 6A/6B Reproduction: TSS Heatmaps**
- **File:** `results/figures/cDC1_DAR_heatmap.png`
- **Description:** ATAC-seq signal at TSS for Gain vs Loss DARs
- **Layout:** 2 rows (Gain/Loss) × 4 columns (WT_1, WT_2, KO_1, KO_2)

### **Figure 6C/6E Reproduction: ATAC vs RNA Scatter**
- **File:** `cDC1_ATAC_vs_RNA.png`, `cDC2_ATAC_vs_RNA.png`
- **Description:** Compare chromatin accessibility changes to gene expression
- **Colors:** Red = both increased, Blue = both decreased, Gray = not significant

---

## Troubleshooting

### **Common Issues**

**1. DiffBind Error: "NA/NaN/Inf in foreign function call"**
- **Solution:** Use manual edgeR implementation (provided in `DiffBind.Rmd`)
- **Cause:** Bug in DiffBind's internal edgeR wrapper

**2. HOMER: Empty motif results**
- **Solution:** Check peak IDs are unique, use summits (1bp) not full peaks
- **Cause:** Duplicate peak IDs or chromosome name mismatch

**3. deepTools: "unrecognized arguments --plotHeight"**
- **Solution:** Remove `--plotHeight` and `--heatmapHeight` parameters
- **Cause:** Older deepTools version in container

**4. IGV: Tracks have different scales**
- **Solution:** Right-click → Set Data Range (0-40) for all tracks
- **Alternative:** Right-click → Group Autoscale

---

## File Formats

### **Peak Files**
- **Format:** narrowPeak (BED6+4)
- **Columns:** chr, start, end, name, score, strand, signalValue, pValue, qValue, peak

### **DAR Files**
- **Format:** BED6
- **Columns:** chr, start, end, peak_id, log2FC, strand
- **Note:** log2FC in score column (column 5)

### **BigWig Files**
- **Normalization:** CPM (counts per million)
- **Resolution:** 10bp bins
- **Use:** Genome browser visualization (IGV)

---

## References

### **Tools Used**

- **Bowtie2** v2.4.5 - Read alignment
- **MACS2** v2.2.7.1 - Peak calling
- **deepTools** v3.5.0 - Coverage tracks and visualization
- **HOMER** v4.11 - Motif finding and annotation
- **DiffBind** v3.10.0 - Differential binding analysis
- **edgeR** v3.42.0 - Statistical testing
- **DESeq2** v1.40.0 - RNA-seq differential expression

### **Key Papers**

1. Original Study: De Sá Fernandes et al., Cell Rep. 2024
2. ATAC-seq Method: Buenrostro et al., Nat Methods. 2013
3. DiffBind: Ross-Innes et al., Nature. 2012
4. edgeR: Robinson et al., Bioinformatics. 2010
5. HOMER: Heinz et al., Mol Cell. 2010

---

## Contact

**Author:** Benjamin Chamis  
**Course:** BF528 - Genomic Data Analysis 
**Institution:** Boston University  
**Semester:** Fall 2025

For questions or issues, please open a GitHub issue or contact via email.

---

## License

This project is for educational purposes as part of BF528 coursework.  
Original data from De Sá Fernandes et al. (Cell Reports, 2024) used with attribution.

---

## Acknowledgments

- **BF528 Teaching Staff** - Course guidance and support
- **Boston University SCC** - Computational resources
- **Original Authors** - Data availability and methodology


## AI Assistance Acknowledgment

This project was completed with assistance from Large Language Models (LLMs), including:
- **Claude 4.5 Sonnet (Anthropic)** - Pipeline development, debugging, code optimization, and documentation
- **ChatGPT (OpenAI)** - Troubleshooting and methodology clarification