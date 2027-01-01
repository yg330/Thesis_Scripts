#!/bin/bash
#SBATCH -A WARRIER-SL3-CPU
#SBATCH -J sLDSC_SPQ_total
#SBATCH -D {UKB_project_directory}SPQ/SPQ_post_GWAS/ldsc_h2_and_rg
#SBATCH -o {UKB_project_directory}SPQ/SPQ_post_GWAS/ldsc_h2_and_rg/sLDSC_SPQ_total_%j.log
#SBATCH -t 3:00:00
#SBATCH -p sapphire
#SBATCH --mem=3G
#SBATCH --cpus-per-task=1
#SBATCH --mail-type=ALL

source /etc/profile.d/modules.sh
eval "$(conda shell.bash hook)"
conda activate ldsc

python2 {project_directory}ldsc/ldsc.py \
--h2 {UKB_project_directory}SPQ/SPQ_post_GWAS/ldsc_munged/total.sumstats.gz \
--ref-ld-chr {project_directory}ldsc/baseline_data/baselineLD. \
--out {UKB_project_directory}SPQ/SPQ_post_GWAS/ldsc_h2_and_rg/SPQ_total_functional_baseline \
--overlap-annot \
--frqfile-chr {project_directory}ldsc/1000G_Phase3_frq/1000G.EUR.QC. \
--w-ld-chr {project_directory}ldsc/1000G_Phase3_weights_hm3_no_MHC/weights.hm3_noMHC.