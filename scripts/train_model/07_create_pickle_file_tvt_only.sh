#!/bin/bash
#SBATCH --partition=fn_short
#SBATCH --job-name=07_create_pickle_file_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --cpus-per-task=1
#SBATCH --output=07_create_pickle_file_bkbc_pas_10x_%A_%a.out
#SBATCH --error=07_create_pickle_file_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=5GB
#SBATCH --time=01:00:00

## TRAIN, VALIDATION, AND TEST SETS
## Run from the repository root: sbatch scripts/train_model/07_create_pickle_file_tvt_only.sh
## Uses 1 fold; change --num_folds below for more.

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
model="BarlowTwins_3"
z_dim=128

#paths
path_to_code="./scripts/train_model/create_pickle_file.py"
split_file_train="./preprocessing_outputs/split_files/${cohort}_${stain}_train_files.txt"
split_file_valid="./preprocessing_outputs/split_files/${cohort}_${stain}_val_files.txt"
split_file_test="./preprocessing_outputs/split_files/${cohort}_${stain}_test_files.txt"
output_pickle_file="./code/Histomorphological-Phenotype-Learning/results/${model}/${dataset}/h${px_size}_w${px_size}_n3_zdim${z_dim}/${dataset}_fold_file.pkl"

python3 $path_to_code \
    --split_file_train $split_file_train \
    --split_file_valid $split_file_valid \
    --split_file_test $split_file_test \
    --output_pickle_file $output_pickle_file \
    --num_folds 1

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
