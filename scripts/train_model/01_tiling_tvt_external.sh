#!/bin/bash
#SBATCH --partition=cpu
#SBATCH --job-name=01_tiling_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --cpus-per-task=40
#SBATCH --output=01_tiling_bkbc_pas_10x_%A_%a.out
#SBATCH --error=01_tiling_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=100GB

## TRAIN, VALIDATION, AND TEST SETS
## Run from the repository root: sbatch scripts/train_model/01_tiling_tvt_external.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10

#paths
path_to_code="./code/DeepPATH/DeepPATH_code/00_preprocessing/0b_tileLoop_deepzoom6.py"
slide_dir="./slides"                     # folder with the whole-slide images
input_paths="${slide_dir}/*.svs"
output_dir="./preprocessing_outputs/${cohort}_${stain}_${px_size}px_tiling_${mag}x"

module load condaenvs/new/openslide_tensorflow

python $path_to_code \
       -s $px_size             `#pixel size (299 recommended for Inception, 224 recommended for HPL pipeline)` \
       -e 0                    `#overlap (increase, if more tiles needed)` \
       -j 40                   `#number of threads` \
       -M $mag                 `#magnification (5x, 10x, 20x)` \
       -p -1                   `#if -1, tiles rescaled to match desired pixel size s` \
       -o $output_dir \
       -B 100 \
       -D 5 \
       -N "57,22,-8,20,10,5" \
       "${input_paths}"

#GitHub: https://github.com/ncoudray/DeepPATH/tree/master/DeepPATH_code
