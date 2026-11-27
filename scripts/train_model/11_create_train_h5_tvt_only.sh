#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=11_create_train_h5_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --cpus-per-task=1
#SBATCH --output=11_create_train_h5_bkbc_pas_10x_%A_%a.out
#SBATCH --error=11_create_train_h5_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=100GB
#SBATCH --time=04:00:00

## FILTERED COMPLETE SET -> FILTERED TRAIN SET
## Run from the repository root: sbatch scripts/train_model/11_create_train_h5_tvt_only.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
model="BarlowTwins_3"
z_dim=128

#paths
path_to_code="./code/Histomorphological-Phenotype-Learning/utilities/tile_cleaning/create_train_h5.py"
pickle_file="./code/Histomorphological-Phenotype-Learning/utilities/files/indexes_to_remove/${dataset}/elbow_complete_train.pkl"
h5_file="./code/Histomorphological-Phenotype-Learning/results/${model}/${dataset}/h${px_size}_w${px_size}_n3_zdim${z_dim}/hdf5_${dataset}_he_complete_filtered.h5"

module load condaenvs/gpu/pathgan_SSL
python3 $path_to_code \
        --pickle_file $pickle_file \
        --h5_file $h5_file

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
