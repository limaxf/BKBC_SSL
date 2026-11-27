#!/usr/bin/env python3

import pandas as pd
import numpy as np
import statsmodels.api as sm
from scipy.stats import norm
import re

def main():
    df=pd.read_csv('KPMP_patient_loadings.csv')
    df_avg = df.groupby('Participant ID', as_index=False)[df.select_dtypes(include='number').columns].mean()
    df_avg.iloc[:,1:]=df_avg.iloc[:,1:]*100
  
    csv=pd.read_excel('Cleaned_KPMP_proteomics_soma_data_ANMLNormalized.xlsx')
    check=pd.merge(df_avg,csv, on='Participant ID',how='inner')
    meta=pd.read_csv("20250325_OpenAccessClinicalData.csv")
    adj_check=pd.merge(check,meta[['Participant ID','Baseline eGFR (ml/min/1.73m2)','Baseline eGFR (ml/min/1.73m2) (Binned)','Sex', 'Age (Years) (Binned)']] , on='Participant ID', how='left')
    adj_check['eGFR'] = adj_check['Baseline eGFR (ml/min/1.73m2)'].fillna(adj_check['Baseline eGFR (ml/min/1.73m2) (Binned)'])
    sex_order = ['Female','Male']
    adj_check['sex'] = adj_check["Sex"].apply(lambda x: sex_order.index(x))
    age_order = ['20-29 Years','30-39 Years', '40-49 Years', '50-59 Years', '60-69 Years', '70-79 Years', '80-89 Years']
    adj_check['age'] = adj_check['Age (Years) (Binned)'].apply(lambda x: age_order.index(x))
    ####################################################################################
    results = []
    unadj = []
    demo = ['age', 'sex']
    demo_gfr_pcr = ['age', 'sex', 'eGFR']
    for cluster in adj_check.columns[1:83]:
        if len(adj_check[cluster].unique())>=10:
            for protein in adj_check.columns[96:-7]:
                for adj in [unadj, demo, demo_gfr_pcr]:
                    if 'eGFR' in adj: 
                        temp=adj_check.dropna()
        
                        X = temp[[cluster] + adj]
                        # X=adj_check[cluster]
                        X=sm.add_constant(X)
                        y=temp[protein]
                        model=sm.OLS(y,X).fit()
                
                        result = {
                                'SeqId': protein,
                                'Adj': adj,
                                # 'Model': '',
                                'N': model.nobs,
                                'Exposure': cluster,
                                'beta': model.params[cluster],
                                'se': model.bse[cluster],
                                'P': 2 * (1 - norm.cdf(np.abs(model.params[cluster] / model.bse[cluster])))
                            }
                        results.append(result)
                    else:
                    
                        
                        # print(cluster, protein, adj)
                        X = adj_check[[cluster] + adj]
                        # X=adj_check[cluster]
                        X=sm.add_constant(X)
                        y=adj_check[protein]
                        model=sm.OLS(y,X).fit()
                
                        result = {
                                'SeqId': protein,
                                'Adj': adj,
                                # 'Model': '',
                                'N': model.nobs,
                                'Exposure': cluster,
                                'beta': model.params[cluster],
                                'se': model.bse[cluster],
                                'P': 2 * (1 - norm.cdf(np.abs(model.params[cluster] / model.bse[cluster])))
                            }
                        results.append(result)
            
    results_df = pd.DataFrame(results)
    # Save results
    results_df.to_csv("KPMP_proteins_v_HPCs_adj_scaled.csv", index=False, encoding='utf-8')

if __name__ == "__main__":
    main()
