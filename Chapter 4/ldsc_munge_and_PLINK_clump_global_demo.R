# This is ldsc_munge and ldsc_h2 analysis for meta_MRI GWAS including UKB and ABCD 
# For UKB, N is located in both .log file in X_GWAS and autosomal_GWAS, but they usually don't sync up with exact number (+-50), potentially due to different .sample file used during .bed file generation. We'll only use number provided in the .log file from autosomal GWAS
# For ABCD, the original log file is lost so we only use one number: Nmax = 4,866
# As N in .meta file will be interpret as sample size in ldsc even when --N is specified, all files are preprocessed by batch_meta_GWAS_munge function by bash code: find . -name "*.meta" -exec sed -i '1s/\bN\b/cohort_N/' {} +

library(data.table, include.only = "fread")
library(tidyverse)
library(glue)

gcta_log_read = function(GWAS_table){
  for (i in seq(nrow(GWAS_table))){
    # read file
    current_path = GWAS_table[i,1]
    
    # read as vector of lines
    current_file = readLines(current_path)
    
    # Find the position of "After matching all the files" for current_file
    result_position = grep("After matching all the files,", current_file)
    
    # find sample size N for current UKB GWAS
    current_UKB_GWAS_N <- as.numeric(gsub("\\D", "", current_file[result_position]))
    
    # save number in table
    GWAS_table[i,2] = current_UKB_GWAS_N
  }
  
  # return results
  return(GWAS_table)
} # find UKB gcta .log file find number of UKB GWAS N

# For Global Phenotypes:
global_UKB_GWAS_path <- glue("{project_directory}meta_MRI_GWAS/UKB_autosomal_GWAS/MRI_Global_GWAS")
global_meta_GWAS_path <- glue("{project_directory}meta_MRI_GWAS/meta_GWAS_UKB_ABCD/global")

# Find N for each UKB GWAS to know what N is for meta-GWAS
GWAS_table = as.data.frame(list.files(global_UKB_GWAS_path, pattern = ".log", full.names = TRUE))
GWAS_table = gcta_log_read(GWAS_table)
colnames(GWAS_table) = c("UKB_GWAS_N_file", "UKB_GWAS_N")
GWAS_table$ABCD_GWAS_N = 4866 # what we know from ABCD GWAS, this will remain the same except for subcortical volume
GWAS_table$meta_GWAS_N = GWAS_table$UKB_GWAS_N + GWAS_table$ABCD_GWAS_N

# merge to grab respective meta_GWAS
GWAS_table$GWAS_base = basename(GWAS_table$UKB_GWAS_N_file)
GWAS_table$GWAS_base = gsub("GWAS_|DTI_|STR_|avg_scaled_|.log", "", GWAS_table$GWAS_base) # format for table merge

meta_GWAS_table = as.data.frame(list.files(global_meta_GWAS_path, pattern = ".meta", full.names = TRUE))
colnames(meta_GWAS_table) = c("meta_GWAS_file")
meta_GWAS_table$GWAS_base = basename(meta_GWAS_table$meta_GWAS_file)
meta_GWAS_table$GWAS_base = gsub("meta_GWAS_|DTI_|STR_|.meta", "", meta_GWAS_table$GWAS_base)

# Generate merged and formatted table as input for the function below
meta_GWAS_info_table = full_join(meta_GWAS_table, GWAS_table)

ldsc_output_dir <- glue("{project_directory}meta_MRI_post_GWAS/ldsc_sumstats/global/")
meta_GWAS_info_table$ldsc_munge_output_path = paste0(ldsc_output_dir, meta_GWAS_info_table$GWAS_base) # munge output path

clumping_output_dir <- glue("{project_directory}meta_MRI_post_GWAS/clumping/global/")
meta_GWAS_info_table$clumping_output_path = paste0(clumping_output_dir, meta_GWAS_info_table$GWAS_base) # clumping output path

meta_GWAS_info_table = meta_GWAS_info_table %>% select(-c(UKB_GWAS_N_file, GWAS_base, UKB_GWAS_N, ABCD_GWAS_N))

# munge function
batch_meta_GWAS_munge <- function(GWAS_table) {
  # Step 0. define important variables
  ldsc_munge_path="/rds/user/yg330/rds-genetics_hpc-Nl99R8pHODQ/ldsc/munge_sumstats.py"
  hm3_path="/rds/user/yg330/rds-genetics_hpc-Nl99R8pHODQ/ldsc/w_hm3.snplist"
  
  # Step 1. find table row length
  nlen = nrow(GWAS_table)
  munge_log="/rds/user/yg330/hpc-work/pgs_img_2/SSHscript/meta_post_GWAS/meta_GWAS_munge_variable.log"
  
  # Step 2: Process each pair of files
  for (i in seq(nlen)) {
    current_meta_GWAS_path = GWAS_table[i,1]
    current_meta_GWAS_N = GWAS_table[i,2]
    current_output_path = GWAS_table[i,3]
    
    # construct grep_command to check if header N is already changed to cohort_N, this is needed because if the header hasn't been changed, it will make ldsc mistaking cohort N (value is either 1 or 2) as sample size
    grep_command <- sprintf(
      "head -n 1 %s | grep -q '\\bN\\b' && ! head -n 1 %s | grep -q '\\bcohort_N\\b'",
      shQuote(current_meta_GWAS_path), shQuote(current_meta_GWAS_path)
    )
    
    # Check if the condition is met
    if (system(grep_command, ignore.stdout = TRUE, ignore.stderr = TRUE) == 0) {
      # Only run sed if N is present but not cohort_N
      sed_command <- sprintf("sed -i '1s/\\bN\\b/cohort_N/' %s", shQuote(current_meta_GWAS_path))
      system(sed_command)
      sed_message = paste(Sys.time(), current_meta_GWAS_path, "Executed command:", sed_command)
      write(sed_message, file = munge_log, append = TRUE)
    } 
    
    # Construct the Bash command
    command <- paste("python2", ldsc_munge_path,
                     "--sumstats", current_meta_GWAS_path, 
                     "--merge-alleles", hm3_path, 
                     "--N", current_meta_GWAS_N,
                     "--out", current_output_path)
    
    # Execute the Bash command
    system(command)
    
    # Optionally log the command
    message = paste(Sys.time(), current_meta_GWAS_path, current_meta_GWAS_N, current_output_path, "Executed command:", command)
    write(message, file = munge_log, append = TRUE)
    write("\n", file = munge_log, append = TRUE)
  }
} # for global .meta files
batch_meta_GWAS_munge(meta_GWAS_info_table)


# clumping
batch_meta_GWAS_clump <- function(GWAS_table) {
  # Step 0. define important variables
  bfile_path=glue("{project_directory}UKB_LD/fileforclumping")
  
  # Step 1. find table row length
  nlen = nrow(GWAS_table)
  clump_log="/rds/user/yg330/hpc-work/pgs_img_2/SSHscript/meta_post_GWAS/meta_GWAS_clumping.log"
  
  # Step 2: Process each pair of files
  for (i in seq(nlen)) {
    current_meta_GWAS_path = GWAS_table[i,1]
    current_output_path = GWAS_table[i,4]
    current_output_path = paste0(current_output_path, "_clump_5_e8_r2_0.1")
    
    # Construct the Bash command
    command <- paste("plink",
                     "--bfile", bfile_path, 
                     "--clump", current_meta_GWAS_path, 
                     "--clump-field P",
                     "--clump-p1 0.00000005",
                     "--clump-p2 1",
                     "--clump-r2 0.1",
                     "--clump-kb 1000",
                     "--threads 15",
                     "--out", current_output_path)
    
    # Execute the Bash command
    system(command)
    
    # Optionally log the command
    message = paste(Sys.time(), current_meta_GWAS_path, current_output_path, "Executed command:", command)
    write(message, file = clump_log, append = TRUE)
    write("\n", file = clump_log, append = TRUE)
  }
}
batch_meta_GWAS_clump(meta_GWAS_info_table)