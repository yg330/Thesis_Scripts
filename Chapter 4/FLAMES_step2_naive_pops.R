# Step 2. Naive PoPS

# read in set up files
All_post_GWAS_file_path <- read.csv("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/UKB/Imaging_genetics/CAMID/meta_MRI_post_GWAS/supplement_results/All_post_GWAS_file_path.txt", sep="")

# read in current slurm array number
array_id <- as.integer(Sys.getenv("SLURM_ARRAY_TASK_ID"))

current_pheno = All_post_GWAS_file_path[array_id,1]
current_folder = paste0("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/UKB/Imaging_genetics/CAMID/meta_MRI_post_GWAS/UKB_FLAMES/", current_pheno)

current_magma_output = paste(current_folder, current_pheno, sep = "/")

# Construct the Bash command: Naive_features (!! --num_feature_chunks 99 !!)
naive_path_pops_feature_folder = "/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/FLAMES/FLAMES_annotation_data/pops_features_pathway_naive/"

naive_path_command <- paste("python /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/pops/pops.py", 
                            "--num_feature_chunks 99",
                            "--magma_prefix", current_magma_output,
                            "--gene_annot_path", paste0(naive_path_pops_feature_folder, "gene_annot.txt"),
                            "--feature_mat_prefix", paste0(naive_path_pops_feature_folder, "munged_features/pops_features"),
                            "--control_features", paste0(naive_path_pops_feature_folder, "control.features"),
                            "--out_prefix", paste0(current_folder, "/", "naive_path_", current_pheno),
                            "--verbose")

# Execute the Bash command
system(naive_path_command)