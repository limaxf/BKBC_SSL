#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=08a_leiden_assignment_round1_new_cohort_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --output=08a_leiden_assignment_round1_new_cohort_pas_10x_%A_%a.out
#SBATCH --error=08a_leiden_assignment_round1_new_cohort_pas_10x_%A_%a.err
#SBATCH --mem=50GB
#SBATCH --time=04:00:00

## NEW / EXTERNAL COHORT: assign tiles to the round-1 BKBC Leiden clusters
## Run from the repository root: sbatch scripts/apply_model/08a_run_representationsleiden_assignment_external_only.sh

#vars
cohort="bkbc"
ext_cohort="new_cohort"
stain="pas"
px_size=224
mag=10
dataset_train="${cohort}_${stain}_${mag}x"
ext_dataset="${ext_cohort}_${stain}_${mag}x"
z_dim=128
model="BarlowTwins_3"
resolution=9.0

#paths
hpl_dir="$(pwd)/code/Histomorphological-Phenotype-Learning"
results_dir="./results/${model}/${dataset_train}/h${px_size}_w${px_size}_n3_zdim${z_dim}"

unset PYTHONPATH
module load singularity/3.9.8
singularity shell --bind ${hpl_dir}:/mnt docker://gcfntnu/scanpy:1.7.0 << eof
cd /mnt/
export NUMBA_CACHE_DIR="./writeable_cache"

python3 ./run_representationsleiden_assignment.py \
        --meta_field leiden_results \
        --folds_pickle "${results_dir}/${dataset_train}_fold_file.pkl" \
        --h5_complete_path "${results_dir}/hdf5_${dataset_train}_he_complete.h5" \
        --h5_additional_path "${results_dir}/hdf5_${ext_dataset}_he_combined.h5" \
        --resolution ${resolution}
eof

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
