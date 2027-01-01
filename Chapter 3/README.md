# Pre-GWAS (Methodology Section 3.2.1 to 3.2.3)
- UKB_SPQ_data_cleaning_demo.Rmd

# GWAS (Methodology Section 3.2.4)
1. In R, source(here("slurm_scheduler.R"))
2. Construct code through UKB_SPQ_data_cleaning_demo.Rmd {# GWAS: construct and submitting slurm job}
3. run constructed code: YG_SPQ_GWAS_demo.sh
4. run ldsc: SPQ_multivariate_ldsc.R
5. run s-ldsc: s_ldsc_SPQ_total_demo.sh

# Post-GWAS: (Methodology Section 3.2.5 to 3.2.10)
## Methodology Section 3.2.5 SNP-based aggregated Tissue and Cellular-based Enrichment Analysis
- Conducted through FUMA

## Methodology Section 3.2.6 Gene Prioritisation Strategy
- magma and hmagma: SPQ_MAGMA_and_H_MAGMA_demo.R
- SMR conducted through online portal

## Methodology Section 3.2.8 Gene-set and Pathway-based Enrichment Analysis
- Conducted mostly through online avaliable tools: FUMA, STRING and SynGo

## Methodology Section 3.2.9 Pair-wise and Conditional Genetic Correlation
- Pair-wise Genetic Correlations: UKB_SPQ_post_GWAS_v3.Rmd {# Chapter 3.3.5 genetic correlation between SPQ and other phenotypes}
- Conditional Genetic Correlation: UKB_SPQ_post_GWAS_v3.Rmd {# Chapter 3.3.6 GNA}

## Methodology Section 3.2.10 Polygenic Risk Score Predictions with SPARK cohort
- UKB_SPQ_post_GWAS_v3.Rmd {# Chapter 3.3.7 PRS/PGS Traits of Interest vs SPQ score}

# Post-GWAS Figure, table and supplementary materials:
- UKB_SPQ_post_GWAS_v3.Rmd
