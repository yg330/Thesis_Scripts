# Set up
library(tidyverse)
library(data.table)
library(glue)
source("{project_directory}UKB/SPQ/.Rprofile")

# read in set up files
SPQ_GWAS.path = glue("{path_SPQ}SPQ_GWAS/GWAS_SPQ_total.fastGWA")

# Magma
# Construct the Bash command
command <- paste(glue("{project_directory}toolbox/magma/magma"), 
                 glue("--bfile {project_directory}toolbox/magma/g1000_eur"), 
                 glue("--gene-annot {project_directory}toolbox/magma/ENSG_3510.genes.annot"),
                 "--pval", SPQ_GWAS.path, "ncol=N",
                 "--gene-model snp-wise=mean",
                 "--out ./SPQ_post_GWAS/gene_prioritisation/SPQ_total_magma")

# Execute the Bash command
system(command)

# H_Magma: iPSC_derived_neuro
# Construct the Bash command
command <- paste(glue("{project_directory}toolbox/magma/magma"), 
                 glue("--bfile {project_directory}toolbox/magma/g1000_eur"), 
                 "--pval", SPQ_GWAS.path,"ncol=N",
                 "--gene-annot", glue("{project_directory}toolbox/hmagma/iPSC_derived_neuro.genes.annot"), 
                 "--out ./SPQ_post_GWAS/gene_prioritisation/SPQ_total_hmagma_iPSC_derived_neuro")

# Execute the Bash command
system(command)

# H_Magma: iPSC_derived_astro
# Construct the Bash command
command <- paste(glue("{project_directory}toolbox/magma/magma"), 
                 glue("--bfile {project_directory}toolbox/magma/g1000_eur"), 
                 "--pval", SPQ_GWAS.path,"ncol=N",
                 "--gene-annot", glue("{project_directory}toolbox/hmagma/iPSC_derived_astro.genes.annot"), 
                 "--out ./SPQ_post_GWAS/gene_prioritisation/SPQ_total_hmagma_iPSC_derived_astro")

# Execute the Bash command
system(command)

# H_Magma: Adult dorsolateral prefrontal cortex
# Construct the Bash command
command <- paste(glue("{project_directory}toolbox/magma/magma"), 
                 glue("--bfile {project_directory}toolbox/magma/g1000_eur"), 
                 "--pval", SPQ_GWAS.path,"ncol=N",
                 "--gene-annot", glue("{project_directory}toolbox/hmagma/Adult_brain.genes.annot"), 
                 "--out ./SPQ_post_GWAS/gene_prioritisation/SPQ_total_hmagma_adult_prefrontal_cortex")

# Execute the Bash command
system(command)

# H_Magma: Fetal paracentral cortex
# Construct the Bash command
command <- paste(glue("{project_directory}toolbox/magma/magma"), 
                 glue("--bfile {project_directory}toolbox/magma/g1000_eur"), 
                 "--pval", SPQ_GWAS.path,"ncol=N",
                 "--gene-annot", glue("{project_directory}toolbox/hmagma/Fetal_brain.genes.annot"), 
                 "--out ./SPQ_post_GWAS/gene_prioritisation/SPQ_total_hmagma_fetal_prefrontal_cortex")

# Execute the Bash command
system(command)

# H_Magma: Neurons sorted from the adult dorsolateral prefrontal
# Construct the Bash command
command <- paste(glue("{project_directory}toolbox/magma/magma"), 
                 glue("--bfile {project_directory}toolbox/magma/g1000_eur"), 
                 "--pval", SPQ_GWAS.path,"ncol=N",
                 "--gene-annot", glue("{project_directory}toolbox/hmagma/Cortical_Neuron.genes.annot"), 
                 "--out ./SPQ_post_GWAS/gene_prioritisation/SPQ_total_hmagma_adult_cortical_neuron")

# Execute the Bash command
system(command)
