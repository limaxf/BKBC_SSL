#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=12b_run_representationsleiden_evaluation_train_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --cpus-per-task=5
#SBATCH --output=12b_run_representationsleiden_evaluation_train_bkbc_pas_10x_%A_%a.out
#SBATCH --error=12b_run_representationsleiden_evaluation_train_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=30GB
#SBATCH --time=01:00:00

## TRAIN SET: evaluate round-2 clusterings across resolutions (elbow / disruption plots)
## Run from the repository root: sbatch scripts/train_model/12b_run_representationsleiden_evaluation_train_tvt_only.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"
model="BarlowTwins_3"
z_dim=128
meta_folder="leiden_results_filtered"

#paths
path_to_code="./code/Histomorphological-Phenotype-Learning/run_representationsleiden_evaluation_train.py"
results_dir="./code/Histomorphological-Phenotype-Learning/results/${model}/${dataset}/h${px_size}_w${px_size}_n3_zdim${z_dim}"
h5_complete_path="${results_dir}/hdf5_${dataset}_he_complete_filtered.h5"
z_latent_train="${results_dir}/hdf5_${dataset}_he_train_filtered.h5"
pickle_file="${results_dir}/${dataset}_fold_file.pkl"
plot_csv="${results_dir}/${meta_folder}/cluster_evaluations_train/cluster_evaluation_metrics.csv"
plot_raw="${results_dir}/${dataset}_train_elbow_disruption.jpg"
plot_weighted="${results_dir}/${dataset}_train_elbow_disruption_patient_weighted.jpg"

module purge

python3 $path_to_code \
        --dataset $dataset \
        --h5_complete_path $h5_complete_path \
        --z_latent_train $z_latent_train \
        --pickle_file $pickle_file \
        --meta_folder $meta_folder \
        --plot_csv $plot_csv \
        --plot_raw $plot_raw \
        --plot_weighted $plot_weighted

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
