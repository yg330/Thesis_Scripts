#!/bin/bash
#SBATCH -A INPUT_ACCOUNT_INFO
#SBATCH -J YG_GRM
#SBATCH -D {UKB_project_directory}yg330/GRM
#SBATCH -o {UKB_project_directory}yg330/script/MakeGRM_26102024_v1.log
#SBATCH -e {UKB_project_directory}yg330/script/MakeGRM_26102024_v1.err
#SBATCH -p sapphire                             # on sapphire partition
#SBATCH -t 12:00:00                              # HH:MM:SS with maximum 12:00:00 for SL3 or 36:00:00 for SL2
#SBATCH --mem=100G
#SBATCH --mail-type=ALL

. /etc/profile.d/modules.sh                # Leave this line (enables the module command)
module purge                               # Removes all modules still loaded
module load rhel8/default-ccl              # REQUIRED - loads the basic environment: rhel8; update this if needed
module load ceuadmin/gcta/1.94.1           # loads GCTA

echo "GCTA Activated, Attempt to Generate GRM Now."

gcta \
--mbfile chromosome_path.txt \
--extract For.GCTA.GRM.combined_UKB_HM3_QC_R2_09_MAF01.snplist.txt \
--make-grm \
--sparse-cutoff 0.05 \
--thread-num 2 \
--out sp0.05_autosome_grm
