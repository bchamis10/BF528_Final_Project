# BF528 Final Project - Benjamin Chamis | Fall 2025

### Publication Information
De Sá Fernandes C, Novoszel P, Gastaldi T, Krauß D, Lang M, Rica R, Kutschat AP, Holcmann M, Ellmeier W, Seruggia D, Strobl H, Sibilia M. The histone deacetylase HDAC1 controls dendritic cell development and anti-tumor immunity. Cell Rep. 2024 Jun 25;43(6):114308. doi: 10.1016/j.celrep.2024.114308. Epub 2024 Jun 2. PMID: 38829740.
https://pubmed.ncbi.nlm.nih.gov/38829740/

### Pipeline Instructions
To run ATACseq pipeline enter below on the command line:
```
nextflow run main.nf -profile cluster,singularity
```

To perform Differentially Accessible Chromatin Analysis, use the DiffBind.Rmd R Markdown file

After DARs are analyzed, perform HOMER motif finding, annotation, and bed file prep by running:
```
nextflow run main2.nf -profile cluster,singularity
```