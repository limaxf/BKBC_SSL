#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=05_run_representationspathology_projection_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --output=05_run_representationspathology_projection_bkbc_pas_10x_%A_%a.out
#SBATCH --error=05_run_representationspathology_projection_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=20GB
#SBATCH --gres=gpu:1

## TRAIN, VALIDATION, AND TEST SETS
## Run from the repository root: sbatch scripts/train_model/05_run_representationspathology_projection_tvt_only.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
model="BarlowTwins_3"
epoch=40
z_dim=128

#paths (relative to ./code/Histomorphological-Phenotype-Learning)
path_to_checkpoint="./data_model_output/${model}/${dataset}/h${px_size}_w${px_size}_n3_zdim${z_dim}/results/epoch_${epoch}/checkpoints/${model}.ckt"
h5_dir="./datasets/${dataset}/he/patches_h${px_size}_w${px_size}"

cd ./code/Histomorphological-Phenotype-Learning

for split in train validation test; do
    python3 ./run_representationspathology_projection.py \
        --checkpoint $path_to_checkpoint \
        --real_hdf5 ${h5_dir}/hdf5_${dataset}_he_${split}.h5 \
        --model $model \
        --dataset $dataset \
        --img_size $px_size
done

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
