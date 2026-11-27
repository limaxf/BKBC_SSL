#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=05_run_representationspathology_projection_new_cohort_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --output=05_run_representationspathology_projection_new_cohort_pas_10x_%A_%a.out
#SBATCH --error=05_run_representationspathology_projection_new_cohort_pas_10x_%A_%a.err
#SBATCH --mem=80GB
#SBATCH --gres=gpu:2

## NEW / EXTERNAL COHORT: embed tiles with the encoder trained on BKBC
## Run from the repository root: sbatch scripts/apply_model/05_run_representationspathology_projection_external_only.sh

#vars
cohort="bkbc"                            # cohort the model was trained on
ext_cohort="new_cohort"                  # new dataset
stain="pas"
px_size=224
mag=10
dataset_train="${cohort}_${stain}_${mag}x"
ext_dataset="${ext_cohort}_${stain}_${mag}x"
model="BarlowTwins_3"
epoch=40
z_dim=128

#paths
repo_dir=$(pwd)
path_to_checkpoint="./data_model_output/${model}/${dataset_train}/h${px_size}_w${px_size}_n3_zdim${z_dim}/results/epoch_${epoch}/checkpoints/${model}.ckt"
path_to_input_h5="${repo_dir}/preprocessing_outputs/${ext_cohort}_${stain}_${px_size}px_jpgtoHDF_${mag}x/hdf5_${ext_dataset}_he_combined.h5"

cd ./code/Histomorphological-Phenotype-Learning
python3 ./run_representationspathology_projection.py \
        --checkpoint $path_to_checkpoint \
        --real_hdf5 $path_to_input_h5 \
        --dataset $dataset_train \
        --model $model \
        --img_size $px_size

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
