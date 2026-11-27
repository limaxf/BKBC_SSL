#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=08a_construct_leiden_cluster_bkbc_pas_10x
#SBATCH --time=3-00:00:00
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --output=08a_construct_leiden_cluster_bkbc_pas_10x_%A_%a.out
#SBATCH --error=08a_construct_leiden_cluster_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=200G

## ROUND 1 LEIDEN CLUSTERING (used to find background/artifact clusters)
## Run from the repository root: sbatch scripts/train_model/08a_construct_leiden_cluster.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
z_dim=128
model="BarlowTwins_3"
resolution=9.0

#paths
hpl_dir="$(pwd)/code/Histomorphological-Phenotype-Learning"
results_dir="./results/${model}/${dataset}/h${px_size}_w${px_size}_n3_zdim${z_dim}"

module load singularity/3.9.8
singularity shell --bind ${hpl_dir}:/mnt docker://gcfntnu/scanpy:1.7.0 << eof
cd /mnt/
export NUMBA_CACHE_DIR="./writeable_cache"

python3 ./run_representationsleiden.py \
 --matching_field slides \
 --meta_field leiden_results \
 --folds_pickle "${results_dir}/${dataset}_fold_file.pkl" \
 --h5_complete_path "${results_dir}/hdf5_${dataset}_he_complete.h5" \
 --resolution ${resolution}
eof

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
