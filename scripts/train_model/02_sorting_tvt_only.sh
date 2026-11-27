#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=02_sorting_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --output=02_sorting_bkbc_pas_10x_%A_%a.out
#SBATCH --error=02_sorting_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=10GB
#SBATCH --gres=gpu:1

## TRAIN, VALIDATION, AND TEST SETS
## Run from the repository root: sbatch scripts/train_model/02_sorting_tvt_only.sh
##
## Before running this script, create three split files (train/val/test) in
## ./preprocessing_outputs/split_files/, each a tab-separated txt with two columns:
## patient/slide ID and label.

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
num_pat_id=8 #number of characters in file name used to code patient ID (must be the first n characters)

#paths (absolute, because this script changes directory below)
repo_dir=$(pwd)
path_to_code="${repo_dir}/code/DeepPATH/DeepPATH_code/00_preprocessing/0d_SortTiles.py"
input_dir="${repo_dir}/preprocessing_outputs/${cohort}_${stain}_${px_size}px_tiling_${mag}x"
output_dir="${repo_dir}/preprocessing_outputs/${cohort}_${stain}_${px_size}px_sorting_${mag}x"
path_to_txt_train="${repo_dir}/preprocessing_outputs/split_files/${cohort}_${stain}_train_files.txt"
path_to_txt_test="${repo_dir}/preprocessing_outputs/split_files/${cohort}_${stain}_test_files.txt"
path_to_txt_val="${repo_dir}/preprocessing_outputs/split_files/${cohort}_${stain}_val_files.txt"

mkdir -p $output_dir
cd $output_dir

module load condaenvs/new/openslide_tensorflow

python $path_to_code \
       --SourceFolder=$input_dir \
       --JsonFile=$path_to_txt_train \
       --Magnification=$mag \
       --MagDiffAllowed=0 `#if specified mag not available for a tile, range allowed instead` \
       --SortingOption=14 `#see Github for sorting options` \
       --PercentValid=0 \
       --PercentTest=0 \
       --PatientID=$num_pat_id

python $path_to_code \
       --SourceFolder=$input_dir \
       --JsonFile=$path_to_txt_test \
       --Magnification=$mag \
       --MagDiffAllowed=0 `#if specified mag not available for a tile, range allowed instead` \
       --SortingOption=14 `#see Github for sorting options` \
       --PercentValid=0 \
       --PercentTest=100 \
       --PatientID=$num_pat_id

python $path_to_code \
       --SourceFolder=$input_dir \
       --JsonFile=$path_to_txt_val \
       --Magnification=$mag \
       --MagDiffAllowed=0 `#if specified mag not available for a tile, range allowed instead` \
       --SortingOption=14 `#see Github for sorting options` \
       --PercentValid=100 \
       --PercentTest=0 \
       --PatientID=$num_pat_id

#GitHub: https://github.com/ncoudray/DeepPATH/tree/master/DeepPATH_code
