#!/bin/bash
#SBATCH -A INPUT_ACCOUNT_INFO
#SBATCH -J YG_GWAS_meta_subcor
#SBATCH -D WORK_DIRECTORY/metaGWAS_UKB_ABCD
#SBATCH -o WORK_DIRECTORY/metaGWAS_UKB_ABCD/global_meta_GWAS_slurm_log.txt
#SBATCH -p sapphire
#SBATCH -t 3:00:00
#SBATCH --mem=100G
#SBATCH --mail-type=ALL

# find extract file to find UKB-based SNPs (Exclude chrXY)
# cat ukb_chr*.QCed.formatted.txt | grep -v "ukb_chrXY.QCed.formatted.txt" > ukb_all_chr.QCed.formatted.txt 

# load PLINK v1.90b7.2 64-bit (11 Dec 2023) as plink2 hasn't implemented meta-analysis capability yet
module load plink/1.9

# load R script
module load R

# Run the R script
Rscript global_meta_GWAS.R