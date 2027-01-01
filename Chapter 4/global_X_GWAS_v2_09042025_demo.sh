#!/bin/bash
#SBATCH -A INPUT_ACCOUNT_DATA
#SBATCH -J YG_GWAS
#SBATCH -D {project_directory}
#SBATCH -o {work_directory}SSHscript/MakeBedXY/X_GWAS_patch_solution_global.log
#SBATCH -p sapphire
#SBATCH -t 30:00
#SBATCH --mem=100G
#SBATCH --mail-type=ALL

# Load modules
. /etc/profile.d/modules.sh                                # Leave this line (enables the module command)
module purge
module load rhel8/default-ccl
module load ceuadmin/gcta/1.94.1

# Define phenotypes
STR_pheno=(CT FI GC GMV IC MC SA)
DTI_pheno=(FA ICVF ISOVF MD OD)

# Define Paths
global_path="{work_directory}result_supplement/imaging_data_v3/global.pheno.QCed.sd.mad.QCed.txt"
log_file="{work_directory}SSHscript/MakeBedXY/X_global_GWAS_mpheno_n_to_phenotpe.log"

STR_COVAR_path="./MRI_GWAS_COVAR/structural.discrete.COVAR.formatted.txt"
DTI_COVAR_path="./MRI_GWAS_COVAR/diffusion.discrete.COVAR.formatted.txt"

# Extract header and skip FID and IID
header=($(head -n 1 "$global_path"))
phenotypes=("${header[@]:2}") # Skip first two columns (FID and IID)

for i in {1..12}; do
  # Remove "global_avg_scaled." from the phenotype name
  current_pheno_raw=${phenotypes[$((i - 1))]} # Raw phenotype name
  current_pheno=${current_pheno_raw#global_avg_scaled.} # Remove prefix
  
  # assign i as current mpheno_n
  current_mpheno_n=$i

  # Determine the appropriate COVAR path based on the phenotype
  if [[ " ${STR_pheno[*]} " == *" $current_pheno "* ]]; then
    current_COVAR=$STR_COVAR_path
    current_COVAR_type="STR"
  elif [[ " ${DTI_pheno[*]} " == *" $current_pheno "* ]]; then
    current_COVAR=$DTI_COVAR_path
    current_COVAR_type="DTI"
  else
    # Log a warning if the phenotype is not in either list and skip this iteration
    echo "Warning: Phenotype '$current_pheno' is not in STR or DTI lists. Skipping..." >> "$log_file"
    continue
  fi

  # Log current variables to the log file as a table row
  printf "%s\t%d\t%s\n" "$current_pheno" "$current_mpheno_n" "$current_COVAR_type" >> "$log_file"

  # Run gcta command
  gcta --fastGWA-mlm \
       --mbfile ./script/GWAS_mbfile.txt \
       --grm-sparse ./GRM/sp0.05_autosome_grm \
       --pheno $global_path \
       --mpheno $current_mpheno_n \
       --qcovar ./MRI_GWAS_COVAR/continous.COVAR.formatted.txt \
       --covar $current_COVAR \
       --keep {work_directory}SSHscript/MakeBedXY/keep_chrX.txt \
       --model-only \
       --out {work_directory}result_supplement/GWAS_X/model_GWAS_${current_COVAR_type}_global_${current_pheno}_as_pheno"$current_mpheno_n"
  
  gcta --bfile ./Bed_no_dup/chrX \
       --load-model {work_directory}result_supplement/GWAS_X/model_GWAS_${current_COVAR_type}_global_${current_pheno}_as_pheno"$current_mpheno_n".fastGWA  \
       --extract {work_directory}genetic_data/ukb_chrX.QCed.formatted.txt \
       --geno 0.1 \
       --out {work_directory}result_supplement/GWAS_X/X_GWAS_${current_COVAR_type}_global_${current_pheno}_as_pheno"$current_mpheno_n"
done
