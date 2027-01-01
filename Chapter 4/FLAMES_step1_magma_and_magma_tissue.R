# Step 1a. Magma

# read in set up files
All_post_GWAS_file_path <- read.csv("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/UKB/Imaging_genetics/CAMID/meta_MRI_post_GWAS/supplement_results/All_post_GWAS_file_path.txt", sep="")

# read in current slurm array number
array_id <- as.integer(Sys.getenv("SLURM_ARRAY_TASK_ID"))

current_pheno = All_post_GWAS_file_path[array_id,1]
current_folder = paste0("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/UKB/Imaging_genetics/CAMID/meta_MRI_post_GWAS/UKB_FLAMES/", current_pheno)

# !! create output folder if folder did not exist yet !!
if (!dir.exists(current_folder)) {
  dir.create(current_folder)
}

current_magma_output = paste(current_folder, current_pheno, sep = "/")

# Construct the Bash command
command <- paste("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/magma/magma", 
                 "--bfile /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/magma/g1000_eur", 
                 "--gene-annot /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/FLAMES/16_Feb_2021_magma_0kb.genes.annot",
                 "--pval", All_post_GWAS_file_path[array_id,2], "ncol=N",
                 "--gene-model snp-wise=mean",
                 "--out", current_magma_output)

# Execute the Bash command
system(command)

# Step 1b. Magma Tissue
current_magma_tissue_input = paste0(current_magma_output, ".genes.raw")

# Construct the Bash command
command <- paste("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/magma/magma", 
                 "--gene-results", current_magma_tissue_input,
                 "--gene-covar /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/FLAMES/FLAMES_annotation_data/gtex_v8_ts_avg_log2TPM.txt", 
                 "--out", current_magma_output)

# Execute the Bash command
system(command)