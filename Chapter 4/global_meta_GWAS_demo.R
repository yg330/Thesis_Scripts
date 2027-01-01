library(data.table, include.only = "fread")
library(glue)

# Original message from Varun about global GWAS coding:

# 1	CT
# 2	FA
# 3	FoldingIdex
# 4	GaussianCurv
# 5	IntrinsicCurv
# 6	MD
# 7	meanCurv
# 8	NODDI_ICVF
# 9	NODDI_ISOVF
# 10	NODDI_OD
# 11	SA
# 12	Vol
# 13 LGI - Confirmed with Varun

# Define Variables
extract_file_path = glue("{work_directory}/genetic_data/ukb_all_chr.QCed.formatted.txt")

global_UKB_GWAS_path = glue("{project_directory}UKB/Imaging_genetics/yg330/meta_MRI_GWAS/UKB_all_GWAS/global")
global_ABCD_GWAS_path = glue("{project_directory}ABCD/GWAS/Imaging_genetics/Cortex_2023_GWAS/Whole_brain")
global_output_dir = glue("{project_directory}UKB/Imaging_genetics/yg330/meta_MRI_GWAS/meta_GWAS_UKB_ABCD/global")

# Fetch the list of GWAS files
UKB_GWAS = list.files(global_UKB_GWAS_path, pattern = "fastGWA", full.names = TRUE)
ABCD_GWAS = list.files(global_ABCD_GWAS_path, pattern = "txt", full.names = TRUE) # Changed due to different naming habits
ABCD_GWAS = ABCD_GWAS[-grep("GWAS13.txt", ABCD_GWAS)] # Additional line added due to excluding LGI in current paper.

log_path = glue("{work_directory}/SSHscript/metaGWAS_UKB_ABCD/global_meta_GWAS_log.txt")


# Function Definition
batch_meta_GWAS_with_V2023 = function(UKB_GWAS_files, ABCD_GWAS_files, output_dir, extract_file_path, log_path = NULL) {
  
  # Step 0: Establish naming dictionary
  global_pheno.dicti = c("CT" = 1, "FA" = 2, "FI" = 3, "GC" = 4, "IC" = 5, "MD" = 6, "MC" = 7, "ICVF" = 8, "ISOVF" = 9, "OD" = 10, "SA" = 11, "GMV" = 12)
  
  # Step 1: Test if the file lengths match
  if (length(ABCD_GWAS_files) != length(UKB_GWAS_files)) {
    stop(paste("Error: Number of ABCD files (", length(ABCD_GWAS_files), 
               ") does not match number of UKB files (", 
               length(UKB_GWAS_files), ")", sep = ""))
  }
  
  # Step 2: Process each pair of files
  for (i in seq_along(UKB_GWAS_files)) {
    # Find the current UKB GWAS file
    current_UKB_GWAS_path = UKB_GWAS_files[i]
    
    # Extract the GWAS name from the UKB file
    current_GWAS_name = basename(current_UKB_GWAS_path)
    current_GWAS_name = gsub("combined_|STR_|DTI_|\\.fastGWA", "", current_GWAS_name)
    
    # Find the matching ABCD GWAS file
    current_GWAS_pheno = strsplit(current_GWAS_name, "_")[[1]][3]
    current_ABCD_num = global_pheno.dicti[current_GWAS_pheno]
    current_ABCD_name = paste0("GWAS", current_ABCD_num, ".txt")
    
    
    current_ABCD_GWAS_path = ABCD_GWAS_files[grep(current_ABCD_name, ABCD_GWAS_files)]
    
    # Report error if no match is found
    if (length(current_ABCD_GWAS_path) == 0) {
      warning(paste("No matching ABCD GWAS file found for UKB file:", current_UKB_GWAS_path))
      next
    }
    
    # Define the output path
    current_output_path = paste0(output_dir, "/meta_", current_GWAS_name)
    
    # Construct the Bash command
    command = paste("plink", 
                     "--meta-analysis", current_UKB_GWAS_path, current_ABCD_GWAS_path, "+", "qt", "report-all", 
                     "--extract", extract_file_path, 
                     "--meta-analysis-bp-field", "POS",
                     "--out", current_output_path)
    
    # Execute the Bash command
    system(command)
    
    # Optionally log the command
    if (!is.null(log_path)) {
      write(paste(Sys.time(), "Executed command:", command), file = log_path, append = TRUE)
    }
  }
}



# Call the function
batch_meta_GWAS_with_V2023(UKB_GWAS, ABCD_GWAS, global_output_dir, extract_file_path, log_path)