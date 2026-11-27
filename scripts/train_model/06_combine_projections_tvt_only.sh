#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=06_combine_projections_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --output=06_combine_projections_bkbc_pas_10x_%A_%a.out
#SBATCH --error=06_combine_projections_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=10GB
#SBATCH --gres=gpu:1

## TRAIN, VALIDATION, AND TEST SETS
## Run from the repository root: sbatch scripts/train_model/06_combine_projections_tvt_only.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
z_dim=128
model="BarlowTwins_3"

#paths
path_to_code="./code/Histomorphological-Phenotype-Learning/utilities/h5_handling/combine_complete_h5.py"
main_path="./code/Histomorphological-Phenotype-Learning"

python3 $path_to_code \
	--img_size $px_size \
	--z_dim $z_dim \
	--dataset $dataset \
	--model $model \
	--main_path $main_path

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
