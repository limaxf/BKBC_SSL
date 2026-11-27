#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=10a_round2_cluster_wrapper_bkbc_pas_10x
#SBATCH --time=01:00:00
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --output=10a_round2_cluster_wrapper_bkbc_pas_10x_%A_%a.out
#SBATCH --error=10a_round2_cluster_wrapper_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=5G

## ROUND 2 LEIDEN CLUSTERING on the filtered tiles (output of 09_drop_tiles.ipynb)
## Submits one SLURM job per resolution; pick the final resolution with step 12b.
## Run from the repository root: sbatch scripts/train_model/10a_round2_cluster_wrapper.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
z_dim=128
model="BarlowTwins_3"
resolutions=(1.0 2.0 3.0 3.5 4.0 4.25 4.5 4.75 5.0 5.25 5.5 5.75 6.0 6.5 7.0 8.0)

#paths
hpl_dir="$(pwd)/code/Histomorphological-Phenotype-Learning"
results_dir="./results/${model}/${dataset}/h${px_size}_w${px_size}_n3_zdim${z_dim}"

for resolution in "${resolutions[@]}"; do
    sbatch --job-name=10_round2_${dataset}_r${resolution} \
           --time=08:00:00 \
           --mem=25G \
           --output=10_round2_${dataset}_r${resolution}_%A_%a.out \
           --error=10_round2_${dataset}_r${resolution}_%A_%a.err \
           --wrap="module load singularity/3.9.8; \
                    singularity exec --bind ${hpl_dir}:/mnt docker://gcfntnu/scanpy:1.7.0 bash -c '\
                    cd /mnt/ && export NUMBA_CACHE_DIR=./writeable_cache && \
                    python3 ./run_representationsleiden.py \
                     --matching_field slides \
                     --meta_field leiden_results_filtered \
                     --folds_pickle ${results_dir}/${dataset}_fold_file.pkl \
                     --h5_complete_path ${results_dir}/hdf5_${dataset}_he_complete_filtered.h5 \
                     --resolution ${resolution}'"
done

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
