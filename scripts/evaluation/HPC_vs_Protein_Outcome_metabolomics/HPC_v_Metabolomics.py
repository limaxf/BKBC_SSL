import pandas as pd
import numpy as np
import statsmodels.api as sm
from scipy.stats import norm
import re
import matplotlib.pyplot as plt

def main():
    # Load datasets
    df = pd.read_csv(f'./scripts/evaluation/HPC_vs_Protein_Outcome_metabolomics/patient_loadings/{dataset}C_WSI_representation.csv') \
          .rename(columns={'Unnamed: 0': 'StudyID'})
    df.iloc[:, 1:] = df.iloc[:, 1:] * 100

    csv = pd.read_stata(f'./scripts/evaluation/HPC_vs_Protein_Outcome_metabolomics/bkbc_dta/BKBC_Metabolon.dta')
    check = pd.merge(df, csv, on='StudyID', how='inner')

    meta = pd.read_csv("./bkbc.csv")
    adj_check = pd.merge(check, meta[['StudyID', 'egfr_2021', 'female', 'age', 'logpACR']], on='StudyID', how='left')

    # Define adjustment sets
    results = []
    unadj = []
    demo = ['age', 'female']
    demo_gfr_pcr = ['age', 'female', 'egfr_2021']

    for cluster in adj_check.columns[1:83]:
        for protein in adj_check.columns[84:-4]:
            for adj in [unadj, demo, demo_gfr_pcr]:
                adj_list = [adj] if isinstance(adj, str) else adj
                missing_count = adj_check[adj_list].isna().sum().sum()

                if (
                    adj_check[cluster].isna().sum() == len(adj_check) or
                    adj_check[protein].isna().sum() == len(adj_check) or
                    missing_count == len(adj_check)
                ):
                    continue

                print(cluster, protein, adj)

                X = adj_check[[cluster] + adj_list]
                X = sm.add_constant(X)
                y = adj_check[protein]

                try:
                    model = sm.OLS(y, X).fit()

                    result = {
                        'SeqId': protein,
                        'Adj': ','.join(adj_list) if adj_list else 'Unadjusted',
                        'N': model.nobs,
                        'Exposure': cluster,
                        'beta': model.params[cluster],
                        'se': model.bse[cluster],
                        'P': 2 * (1 - norm.cdf(np.abs(model.params[cluster] / model.bse[cluster])))
                    }
                    results.append(result)
                except Exception as e:
                    print(f"Model failed for {cluster}, {protein}, {adj}: {e}")
                    continue

    # Save results
    results_df = pd.DataFrame(results)
    results_df.to_csv("BKBC_Metabolomics_vs_HPCs.csv", index=False, encoding='utf-8')

if __name__ == "__main__":
    main()

