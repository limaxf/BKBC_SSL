import pandas as pd
import numpy as np
import pickle
import copy
import math
import os
import argparse

##### Main #######
parser = argparse.ArgumentParser(description='Script to create pickle file using a complete h5 file and a metadata file.')
parser.add_argument('--split_file_train', dest='split_file_train', type=str, default=None, help='Train text file with id and type columns.')
parser.add_argument('--split_file_valid', dest='split_file_valid', type=str, default=None, help='Valid text file with id and type columns.')
parser.add_argument('--split_file_test', dest='split_file_test', type=str, default=None, help='Test text file with id and type columns.')
parser.add_argument('--output_pickle_file', dest='output_pickle_file',  type=str, default=None, help='Path for the output pickle file.')
parser.add_argument('--num_folds', dest='num_folds',  type=int, default=None, help='Number of folds for Leiden clustering.')
args           = parser.parse_args()
split_file_train = args.split_file_train
split_file_valid = args.split_file_valid
split_file_test = args.split_file_test
output_pickle_file = args.output_pickle_file
num_folds = args.num_folds

def store_data(data, file_path):
    with open(file_path, 'wb') as file:
        pickle.dump(data, file)

#create train, valid, and test lists
train_csv    = pd.read_csv(split_file_train, sep='\t')
train_list = train_csv['id'].tolist()
if split_file_valid==None:
    valid_list = []
    test_list = []
else:
    valid_csv    = pd.read_csv(split_file_valid, sep='\t')
    valid_list = valid_csv['id'].tolist()
    test_csv    = pd.read_csv(split_file_test, sep='\t')
    test_list = test_csv['id'].tolist()

#create fold_list
n = 0            
fold_list=[]
for i in range(num_folds):
    fold_list.append(n)
    n+=1
    
# Fit for legacy code.
final_folds = dict()
for i, cohort in enumerate(fold_list):
    final_folds[i] = dict()
    final_folds[i]['train'] = [(pat, None, None) for pat in train_list]
    final_folds[i]['valid'] = [(pat, None, None) for pat in valid_list]
    final_folds[i]['test']  = [(pat, None, None) for pat in test_list]
    
print(final_folds)

store_data(final_folds, output_pickle_file)

