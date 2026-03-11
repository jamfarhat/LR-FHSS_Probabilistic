from lrfhss.run import *
import time
from joblib import Parallel, delayed
import numpy as np
import matplotlib.pyplot as plt
import scipy as sp
import pickle
import pandas as pd

print(f"Initializing simulation...")

#nNodes_points = 15
#nNodes_min = 1000
#nNodes_max = 200000
#nNodes = np.linspace(nNodes_min, nNodes_max, nNodes_points, dtype=int)//8
nNodes_step=[1000, 10000, 20000, 30000, 40000, 50000, 60000, 70000, 80000, 90000, 100000, 110000, 120000, 130000, 140000, 150000, 160000, 170000, 180000, 190000, 200000]
nNodes=[]
nNodes[:] = [int(x/8) for x in nNodes_step]
loops = 6

#A vector containing optimal combination of headers and code rates for each number of devices. The last parameters represent the payload and threshold. 
    #If the value is zero, it is computed internally within the Setting class.
    # [0] - Header
    # [1] - Code
    # [2] - payload
    # [3] - threshold
    # [4] - time on air
    # [5] - probability of choice
    
Strategy_DR9=[[2, '2/3', 0, 0, 0, 1]]
Strategy_DR8=[[3, '1/3', 0, 0, 0, 1]]         

start = time.perf_counter()

success_h1 = []
success_h2 = []
transmitted_h1 = []
transmitted_h2 = []
payload_h1 = []
payload_h2 = []
headers_h1 = []
headers_h2 = []
packets_h1 = []
packets_h2 = []

success_eqn = np.array([])

#For each number of nodes point, run the simulation "loops" times
for n in nNodes:
    print(f"Number of nodes {n}.")

    s = Settings(number_nodes = n, options_transmission=Strategy_DR9, payload_size=50)
    resultado = Parallel(n_jobs=8) (delayed(run_sim)(s, seed = seed) for seed in range(0,loops))
    results_np=np.array(resultado)
    success_h1.append(np.mean(results_np[:, 0]))
    transmitted_h1.append(np.mean(results_np[:, 1]))
    payload_h1.append(np.mean(results_np[:, 2]))
    headers_h1.append(np.mean(results_np[:, 3]))
    packets_h1.append(np.mean(results_np[:, 4]))
    
    s = Settings(number_nodes = n, options_transmission=Strategy_DR8, payload_size=50)
    resultado = Parallel(n_jobs=8) (delayed(run_sim)(s, seed = seed) for seed in range(0,loops))
    results_np=np.array(resultado)
    success_h2.append(np.mean(results_np[:, 0]))
    transmitted_h2.append(np.mean(results_np[:, 1]))
    payload_h2.append(np.mean(results_np[:, 2]))
    headers_h2.append(np.mean(results_np[:, 3]))
    packets_h2.append(np.mean(results_np[:, 4]))
   
  
print(f"The simulation lasted {time.perf_counter()-start} seconds.")


df = pd.DataFrame({'Success': success_h1, 'Transmitted': transmitted_h1, 'Payload': payload_h1, 'Headers': headers_h1, 'Packets': packets_h1}, index = nNodes)
df.to_csv('data_v3\CodeRate1_50b.csv', index=False)

df = pd.DataFrame({'Success': success_h2, 'Transmitted': transmitted_h2, 'Payload': payload_h2, 'Headers': headers_h2, 'Packets': packets_h2}, index = nNodes)
df.to_csv('data_v3\CodeRate2_50b.csv', index=False)