#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --time=01:00:00
#SBATCH --job-name=02_jpgtoHDF_new_cohort_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=60
#SBATCH --cpus-per-task=1
#SBATCH --output=02_jpgtoHDF_new_cohort_pas_10x_%A.out
#SBATCH --error=02_jpgtoHDF_new_cohort_pas_10x_%A.err
#SBATCH --mem=50GB
#SBATCH --gres=gpu:1

## NEW / EXTERNAL COHORT
## Run from the repository root: sbatch scripts/apply_model/02_jpgtoHDF_external_only.sh

#vars
ext_cohort="new_cohort"
stain="pas"
px_size=224
mag=10
ext_dataset="${ext_cohort}_${stain}_${mag}x"
n_chunks=60 #must match ntasks above

#paths
path_to_code="./code/DeepPATH/DeepPATH_code/00_preprocessing/0e_jpgtoHDF.py"
input_dir="./preprocessing_outputs/${ext_cohort}_${stain}_${px_size}px_tiling_${mag}x"
output_dir="./preprocessing_outputs/${ext_cohort}_${stain}_${px_size}px_jpgtoHDF_${mag}x"
output_file_combined="${output_dir}/hdf5_${ext_dataset}_he_combined.h5"

mkdir -p $output_dir

module unload python
module unload gcc
module load openmpi/3.1.0-mt
module load python/cpu/3.6.5

mpirun -n $n_chunks python $path_to_code \
                         --mag $mag \
                         --input_path $input_dir \
                         --output $output_file_combined \
                         --chunks $n_chunks \
                         --sub_chunks 20 \
                         --wSize $px_size \
                         --mode 0 \
                         --subset='combined'

#GitHub: https://github.com/ncoudray/DeepPATH/tree/master/DeepPATH_code
