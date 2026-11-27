#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --job-name=04_run_representationspathology_bkbc_pas_10x
#SBATCH --mail-type=END,FAIL
##SBATCH --mail-user=your_email@example.com
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --output=04_run_representationspathology_bkbc_pas_10x_%A_%a.out
#SBATCH --error=04_run_representationspathology_bkbc_pas_10x_%A_%a.err
#SBATCH --mem=180GB
#SBATCH --gres=gpu:1

## TRAIN AND VALIDATION SETS
## Run from the repository root: sbatch scripts/train_model/04_run_representationspathology_tvt_only.sh

#vars
cohort="bkbc"
stain="pas"
px_size=224
mag=10
dataset="${cohort}_${stain}_${mag}x"

#paths
repo_dir=$(pwd)
input_dir="${repo_dir}/preprocessing_outputs/${cohort}_${stain}_${px_size}px_jpgtoHDF_${mag}x"
path_to_dataset="${repo_dir}/code/Histomorphological-Phenotype-Learning/datasets/${dataset}"

#set up the HPL dataset folder structure and link the HDF5 files from step 03
mkdir -p ${path_to_dataset}/he/patches_h${px_size}_w${px_size}
for split in train validation test; do
    ln -sf ${input_dir}/hdf5_${dataset}_he_${split}.h5 \
           ${path_to_dataset}/he/patches_h${px_size}_w${px_size}/hdf5_${dataset}_he_${split}.h5
done

#HPL writes its outputs (data_model_output/) relative to the working directory
cd ./code/Histomorphological-Phenotype-Learning
python3 ./run_representationspathology.py \
	--img_size $px_size \
	--batch_size 64 `#default size is 64` \
	--epochs 40 `#default is 40 epochs` \
	--z_dim 128 `#latent space size for constrastive loss` \
	--model BarlowTwins_3 `#type of model (SimCLR, RelationalReasoning, BarlowTwins)` \
	--dataset $dataset \
	--check_every 1 `#save checkpoint and project samples every n epcohs` \
	--report `#report latent Space progress`

#GitHub: https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning
