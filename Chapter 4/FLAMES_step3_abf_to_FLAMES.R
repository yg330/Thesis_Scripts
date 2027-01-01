# Step 3a. Run Finemapping abf 
library(tidyverse)
library(coloc)
library(data.table, include.only = "fread")

# read in set up files
All_post_GWAS_file_path <- read.csv("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/UKB/Imaging_genetics/CAMID/meta_MRI_post_GWAS/supplement_results/All_post_GWAS_file_path.txt", sep="")

# read in current slurm array number
array_id <- as.integer(Sys.getenv("SLURM_ARRAY_TASK_ID"))

current_pheno = All_post_GWAS_file_path[array_id,1]
current_folder = paste0("/rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/UKB/Imaging_genetics/CAMID/meta_MRI_post_GWAS/UKB_FLAMES/", current_pheno)
  
# set abf finemapping parameters
munged_coloc_folder = "/rds/user/CAMID/hpc-work/pgs_img_2/Rscript/hyprcoloc/munged_coloc_files/" # this contains all sig.locus for all traits
current_munged_coloc_files = list.files(munged_coloc_folder, full.names = TRUE, pattern = paste0(current_pheno, ".txt"))

# !! create output folder if folder did not exist yet !!
current_abf_folder = paste0(current_folder, "/", "abf/")

if (!dir.exists(current_abf_folder)) {
  dir.create(current_abf_folder)
}

for (locus_trait in current_munged_coloc_files) {
  current_finemapping_name = basename(locus_trait)
  current_finemapping_trait = fread(locus_trait) %>% drop_na() # The NA in SNPs might be due to extremely small beta, but we drop them at this time
  
  current_beta = current_finemapping_trait$BETA
  current_varbeta = current_finemapping_trait$SE^2
  current_abf.df = list(beta = current_beta, varbeta = current_varbeta, N = max(current_finemapping_trait$N), 
                        snp = current_finemapping_trait$SNP, type = "quant", sdY=1)
  current_abf.result = finemap.abf(dataset=current_abf.df)
  
  # generate 95% credible set as requested by FLAMES
  credible_set = current_abf.result %>%
    arrange(desc(SNP.PP)) %>%
    mutate(cumsum_pp = cumsum(SNP.PP))
  credible_set = credible_set[1:min(which(credible_set$cumsum_pp >= 0.95)), ]
  
  credible_set_FLAMES = current_finemapping_trait %>% filter(SNP %in% credible_set$snp) %>% mutate(FLAME_NAME = paste(CHR, POS, A1, A2, sep = ":"))
  credible_set_FLAMES = full_join(credible_set, credible_set_FLAMES, join_by(snp == SNP)) %>% select(FLAME_NAME, SNP.PP)
  
  # write results
  credible_set_path = paste0(current_abf_folder, "/",current_finemapping_name)
  write.table(credible_set_FLAMES, credible_set_path, row.names = FALSE, sep="\t", quote = FALSE) # FLAMES requested tab-separated columns
}

# Step 3b. generate master finemapping result path file for FLAMES annotate -id
abf_results = list.files(current_abf_folder, full.names = TRUE)
LD_id = sub("LD_(\\d+)_.*", "\\1", basename(abf_results))

current_FLAMES_annotate_folder = paste0(current_folder, "/", "FLAMES_annotate/")

if (!dir.exists(current_FLAMES_annotate_folder)) {
  dir.create(current_FLAMES_annotate_folder)
}

master.cs95.path.df = data.frame(Filename = abf_results, GenomicLocus = LD_id, 
                               Annotfiles = paste0(current_FLAMES_annotate_folder, "FLAMES_annotated_", basename(abf_results)))
master.cs95.path.name = paste0(current_folder, "/", "master_abf_result_file_paths.txt")
write.table(master.cs95.path.df, master.cs95.path.name, row.names = FALSE, quote = FALSE, sep = "\t")

# Step 3c. Construct FLAMES annotate command

# Construct the Bash command
command <- paste("python /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/FLAMES/FLAMES/FLAMES.py annotate", 
                 "-a /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/FLAMES/FLAMES_annotation_data/Annotation_data/",
                 "-l /rds/user/CAMID/hpc-work/pgs_img_2/SSHscript/GWAS_FLAME/FLAMES_pipeline_v2/LD_block_formatted.txt",
                 "-cv /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/ensembl-vep/vep",
                 "-vc /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/ensembl-vep",
                 "-t /usr/local/software/spack/spack-views/rocky8-icelake-20220710/htslib-1.14/gcc-11.3.0/wwc5wqv5eqrpmjthrygsnxw2kqykre3m/bin/tabix",
                 "-cf /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/CADD/whole_genome_SNVs.tsv.gz",                
                 "-sc FLAME_NAME",
                 "-pc SNP.PP",
                 "-id", master.cs95.path.name,
                 "-p", list.files(current_folder, ".preds", full.names = TRUE),
                 "-m", list.files(current_folder, ".genes.out", full.names = TRUE),
                 "-mt", list.files(current_folder, ".gsa.out", full.names = TRUE),
                 "-o", current_folder)

# Execute the Bash command
system(command)

# FLAMES Result
command <- paste("python /rds/user/CAMID/rds-genetics_hpc-Nl99R8pHODQ/toolbox/FLAMES/FLAMES/FLAMES.py FLAMES", 
                 "-id", master.cs95.path.name,
                 "-o", current_folder)

# Execute the Bash command
system(command)