<div align="center">

# Self-supervised learning links histomorphological phenotypes to molecular signatures and clinical features in chronic kidney disease

[![Python](https://img.shields.io/badge/python-3.8-blue.svg)](https://www.python.org/)
[![TensorFlow](https://img.shields.io/badge/tensorflow-1.15-orange.svg)](https://github.com/NVIDIA/tensorflow)
[![Model](https://img.shields.io/badge/SSL-Barlow%20Twins-purple.svg)](https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning)
[![Paper](https://img.shields.io/badge/paper-coming%20soon-lightgrey.svg)](#citation)

</div>

---

This repository contains the code for our study of whole-slide kidney biopsy images from the **Boston Kidney Biopsy Cohort (BKBC)**. We train a self-supervised **Barlow Twins** encoder on biopsy tiles, group tiles into **Histomorphological Phenotype Clusters (HPCs)** with Leiden clustering, and then:

- represent each patient by their **HPC loadings**
- group patients into **phenotype profiles**
- link profiles to **kidney failure risk** (Cox hazard ratios)
- associate HPCs with **plasma proteomics and metabolomics**
- validate in external cohorts (e.g., KPMP)

```
 WSIs ─▶ Tiling ─▶ HDF5 ─▶ Barlow Twins SSL ─▶ Tile embeddings ─▶ Leiden (HPCs)
                                                                       │
          ┌──────────────────────────┬─────────────────────────────────┤
          ▼                          ▼                                 ▼
   Patient HPC loadings ─▶ Phenotype profiles ─▶ Survival (HR)   Proteomics / Metabolomics
```

## Repository structure

```
.
├── code/                       # external dependencies (clone here, see Setup)
├── requirements.txt
└── scripts/
    ├── train_model/            # 01–12: train SSL model and build HPCs
    ├── apply_model/            # project a new cohort onto the trained model and HPCs
    └── evaluation/
        ├── Analysis_BKBC.ipynb                    # all downstream analyses and figures
        └── HPC_vs_Protein_Outcome_metabolomics/
            ├── HPC_vs_Protein_Outcome_v2.py       # HPC ↔ proteomics regressions
            └── HPC_v_Metabolomics.py              # HPC ↔ metabolomics regressions
```

## Setup

```bash
git clone https://github.com/limaxf/BKBC_SSL.git
cd BKBC_SSL

# External pipelines used for preprocessing, SSL and clustering
git clone https://github.com/ncoudray/DeepPATH.git                                  code/DeepPATH
git clone https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning.git  code/Histomorphological-Phenotype-Learning

pip install -r requirements.txt
```

> [!NOTE]
> The scripts were written for a SLURM HPC cluster (`module load`, `mpirun`, `singularity`). Leiden clustering runs inside the `docker://gcfntnu/scanpy:1.7.0` container. **Run every script from the repository root**, e.g. `sbatch scripts/train_model/01_tiling_tvt_external.sh`. Change the variables at the top of each script for your setup.

**Defaults:** `cohort="bkbc"` · `stain="pas"` · 224 × 224 px tiles · 10× magnification · Barlow Twins · `z_dim = 128` · 40 epochs. Put the slides in `./slides/` and the train/val/test split files in `./preprocessing_outputs/split_files/`.

## 1. Train the model

Run the scripts in `scripts/train_model/` in order:

| Step | Script | What it does |
|:--:|---|---|
| 01 | `01_tiling_tvt_external.sh` | Tile WSIs (`.svs`) with DeepPATH |
| 02 | `02_sorting_tvt_only.sh` | Sort tiles into train/valid/test by patient split files |
| 03 | `03_jpgtoHDF_tvt_only.sh` | Pack tiles into HDF5 |
| 04 | `04_run_representationspathology_tvt_only.sh` | **Train the Barlow Twins SSL encoder** |
| 05 | `05_run_representationspathology_projection_tvt_only.sh` | Project tiles into the latent space |
| 06 | `06_combine_projections_tvt_only.sh` | Merge projections into one complete H5 |
| 07 | `07_create_pickle_file_tvt_only.sh` | Create the fold file (`create_pickle_file.py`) |
| 08a | `08a_construct_leiden_cluster.sh` | Round-1 Leiden clustering (resolution 9.0) |
| 09 | `09_drop_tiles.ipynb` | Remove background and artifact clusters |
| 10a | `10a_round2_cluster_wrapper.sh` | Round-2 Leiden clustering over a range of resolutions |
| 11 | `11_create_train_h5_tvt_only.sh` | Build the filtered training H5 |
| 12b | `12b_run_representationsleiden_evaluation_train_tvt_only.sh` | Evaluate clusters (elbow / disruption) to pick the final resolution |

## 2. Apply the model to a new cohort

Use the trained checkpoint and HPC definitions on a new dataset with `scripts/apply_model/`. Set `ext_cohort` (default `new_cohort`) to the new dataset's name and put its slides in `./slides_<ext_cohort>/`. `cohort="bkbc"` refers to the trained reference model.

| Step | Script | What it does |
|:--:|---|---|
| 01 | `01_tiling_tvt_external.sh` | Tile the new WSIs |
| 02 | `02_jpgtoHDF_external_only.sh` | Pack tiles into one combined HDF5 |
| 05 | `05_run_representationspathology_projection_external_only.sh` | Embed tiles with the trained encoder |
| 08a | `08a_run_representationsleiden_assignment_external_only.sh` | Assign tiles to round-1 clusters |
| 09 | `09_drop_tiles.ipynb` | Remove background and artifact tiles |
| 10b | `10b_round2_leidenassignment.sh` | Assign tiles to the final HPCs (resolution 4.5) |

The output is a per-tile HPC assignment. The analysis notebook turns it into patient-level HPC loadings.

## 3. Downstream analysis

All analyses are in **`scripts/evaluation/Analysis_BKBC.ipynb`**:

| Analysis | Description |
|---|---|
| 🧾 **Cohort characteristics** | Table 1 for BKBC and the external cohorts (KPMP, SNUH-DN) |
| 🧩 **Patient HPC loadings** | Each WSI or patient represented as its fraction of tiles in each HPC |
| 🗺️ **Phenotype profiles** | Hierarchical clustering of patients into profiles, with heatmaps; new patients assigned by nearest centroid |
| 📉 **Survival** | Kaplan–Meier curves and Cox hazard ratios for kidney failure: unadjusted, adjusted for age and sex, and fully adjusted (+ eGFR, log ACR) |
| 🧬 **Proteomics** | HPC ↔ protein associations: volcano plots, Bonferroni correction, beta–beta replication plots across cohorts |
| ⚗️ **Metabolomics** | HPC ↔ metabolite associations with volcano plots |

The regression tables used by the notebook are generated by:

```bash
cd scripts/evaluation/HPC_vs_Protein_Outcome_metabolomics
python HPC_vs_Protein_Outcome_v2.py   # linear models: protein ~ HPC (+ covariates)
python HPC_v_Metabolomics.py          # linear models: metabolite ~ HPC (+ covariates)
```

Each HPC–analyte pair is fit as an OLS model in three adjustment tiers: unadjusted, demographic (age, sex), and demographic + kidney function.

## Data availability

Whole-slide images, clinical outcomes and omics data are **not included** because of patient privacy. KPMP data can be requested from the [Kidney Precision Medicine Project](https://atlas.kpmp.org/). Access to BKBC data is available from the corresponding authors on reasonable request.

## Acknowledgements

This work builds on these open-source projects:
- [DeepPATH](https://github.com/ncoudray/DeepPATH) for WSI tiling and preprocessing
- [Histomorphological Phenotype Learning](https://github.com/AdalbertoCq/Histomorphological-Phenotype-Learning) for the SSL framework and Leiden-based HPCs

## Citation

```bibtex
@article{BKBC_SSL,
  title   = {Self-supervised learning links histomorphological phenotypes to molecular signatures and clinical features in chronic kidney disease},
  author  = {TBD},
  journal = {TBD},
  year    = {2026}
}
```

## Contact

For questions, please open an [issue](https://github.com/limaxf/BKBC_SSL/issues).
