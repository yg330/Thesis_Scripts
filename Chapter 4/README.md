# Pre-GWAS (Methodology Section 4.2.1 to 4.2.3)
- UKB_data_preprocessing_v3.Rmd
- ABCD_data_preprocessing.Rmd

# GWAS (Methodology Section 4.2.4) [Note. All Code Example Shown here was Repeated for Regional; Tract and Sub-Cortical Volume]
- GCTA-fastGWA-mlm code example:
     - GCTA_GRM_26102024_v1_demo.sh
     - global_GWAS.mad_v2_16012025_demo.sh
- GCTA-fastGWA-mlm on X Chromosome code example:
     - global_X_GWAS_v2_09042025_demo.sh
- PLINK meta-GWAS code example:
     - global_meta_GWAS_demo.R
     - global_meta_GWAS_demo.sh

# Post-GWAS: (Methodology Section 4.2.5 to 4.2.12)
## Methodology Section 4.2.5: Identification of independent significant and novel loci
1. ldsc_munge_and_PLINK_clump_global_demo.R
2. Post_GWAS_analysis.Rmd {# Section 2: Comparison with previous imaging GWAS}
3. find_novel_loci_plink_clump.sh

## Methodology Section 4.2.6: Co-localisation and generation of specificity and pleiotropic score
1. Loci Co-localisation through hyprcoloc: UKB_hyprcoloc_edited_v3.Rmd
2. Generation of Specificity and Pleiotropic Score: Post_GWAS_analysis.Rmd {# Section 3: Widespread Pleitropy and regions of specificity}

## Methodology Section 4.2.7: Construction of the Genetic Correlation Matrix and Clustering Analysis
1. Construction of the Genetic Correlation Matrix: MRI_within_rg_matrix_construction.Rmd
2. UpSet and Clustering Analysis: Post_GWAS_analysis.Rmd {# Section 4: Co-localisation, Clustering and Network Analysis for identifying latent structures}

## Methodology Section 4.2.8: Gene prioritisation through FLAMES
1. UKB_FLAMES_gene_prioritisation.Rmd
   - FLAMES_step1_magma_and_magma_tissue.R
   - FLAMES_step2_naive_pops.R
   - FLAMES_step3_abf_to_FLAMES.R
3. Post_GWAS_analysis.Rmd {# Section 5: FLAMES and Enrichment Analysis ## FLAMES}

## Methodology Section 4.2.9: Developmental Cell-Type Specificity Enrichment Analysis
- Post_GWAS_analysis.Rmd {# Section 5: FLAMES and Enrichment Analysis ## Cell Type+Timepoint+Location Enrichment Analysis}

## Methodology Section 4.2.10: Biological Pathway-based Gene-set Enrichment Analysis
- ClusterProfiler_Enrichment.Rmd

## Methodology Section 4.2.11: Autism Gene-set Enrichment within MRI Modality Family
- Post_GWAS_analysis.Rmd {# Section 6: Autism gene enrichment}

## Methodology Section 4.2.12: Pairwise Genetic correlation between IDP, Autism and Autistic Traits 
1. Autism_vs_MRI_rg_generation.Rmd
2. Post_GWAS_analysis.Rmd {# Section 7: rg with Autism and Autistic Traits}

# Post-GWAS Figure, table and supplementary materials:
- Post_GWAS_analysis.Rmd
