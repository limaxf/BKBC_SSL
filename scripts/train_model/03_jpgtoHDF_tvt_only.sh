#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=03_jpgtoHDF_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=40
#SBATCH --cpus-per-task=1
#SBATCH --output=03_jpgtoHDF_bkbc_pas_10x_%A.out
#SBATCH --error=03_jpgtoHDF_bkbc_pas_10x_%A.err
#SBATCH --mem=50GB
#SBATCH --gres=gpu:1

## TRAIN, VALIDATION, AND TEST SETS
## Run from the repository root: sbatch scripts/train_model/03_jpgtoHDF_tvt_only.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
n_chunks=40 #must match ntasks above

#paths
path_to_code="./code/DeepPATH/DeepPATH_code/00_preprocessing/0e_jpgtoHDF.py"
input_dir="./preprocessing_outputs/${cohort}_${stain}_${px_size}px_sorting_${mag}x"
output_dir="./preprocessing_outputs/${cohort}_${stain}_${px_size}px_jpgtoHDF_${mag}x"
output_file_train="${output_dir}/hdf5_${dataset}_he_train.h5"
output_file_valid="${output_dir}/hdf5_${dataset}_he_validation.h5"
output_file_test="${output_dir}/hdf5_${dataset}_he_test.h5"

mkdir -p $output_dir

module unload python
module unload gcc
module load openmpi/3.1.0-mt
module load python/cpu/3.6.5

mpirun -n $n_chunks python $path_to_code \
                         --input_path $input_dir \
                         --output $output_file_train \
                         --chunks $n_chunks \
                         --sub_chunks 20 \
                         --wSize $px_size \
                         --mode 2 `#defines input_path, check GitHub for details` \
                         --subset='train'

mpirun -n $n_chunks python $path_to_code \
                         --input_path $input_dir \
                         --output $output_file_valid \
                         --chunks $n_chunks \
                         --sub_chunks 20 \
                         --wSize $px_size \
                         --mode 2 \
                         --subset='valid'

mpirun -n $n_chunks python $path_to_code \
                         --input_path $input_dir \
                         --output $output_file_test \
                         --chunks $n_chunks \
                         --sub_chunks 20 \
                         --wSize $px_size \
                         --mode 2 \
                         --subset='test'

#GitHub: https://github.com/ncoudray/DeepPATH/tree/master/DeepPATH_code
