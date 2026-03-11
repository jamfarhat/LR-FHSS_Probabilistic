from lrfhss.run import *
import time
from joblib import Parallel, delayed
import numpy as np
import matplotlib.pyplot as plt
import scipy as sp
import pickle
import pandas as pd
import itertools

print(f"Initializing simulation...")

#nNodes_points = 15
#nNodes_min = 1000
#nNodes_max = 200000
#nNodes = np.linspace(nNodes_min, nNodes_max, nNodes_points, dtype=int)//8
nNodes_step=[1000, 10000, 20000, 30000, 40000, 50000, 60000, 70000, 80000, 90000, 100000, 110000, 120000, 130000, 140000, 150000, 160000, 170000, 180000, 190000, 200000]
nNodes=[]
nNodes[:] = [int(x/8) for x in nNodes_step]
loops = 10

#A vector containing optimal combination of headers and code rates for each number of devices. The last parameters represent the payload and threshold. 
    #If the value is zero, it is computed internally within the Setting class.
    # [0] - Header
    # [1] - Code
    # [2] - payload
    # [3] - threshold
    # [4] - time on air
    # [5] - probability of choice

delta_1=[1, 1, 0, 0.05, 0.40, 0.55, 0.70, 0.75, 0.80, 0.85, 0.90, 0.90, 0.90, 0.95, 0.95, 0.95, 0.95, 0.95, 0.95, 0.95, 0.95]
delta_2=[0, 0, 0, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00]
delta_3=[0, 0, 1, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00]
delta_4=[0, 0, 0, 0.05, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00]
delta_5=[0, 0, 0, 0.00, 0.00, 0.00, 0.30, 0.25, 0.20, 0.15, 0.10, 0.10, 0.10, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05]
delta_6=[0, 0, 0, 0.90, 0.60, 0.45, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00]


start = time.perf_counter()

success_packets = []
transmitted_packets = []
payload_packets = []
headers_packets = []
packets_packets = []

a=0
for n in nNodes:
    print(f"Number of nodes {n}.")

    options=[[1, '5/6', 0, 0, 0, delta_1[a]]]
    options.append([1, '2/3', 0, 0, 0, delta_2[a]]) 
    options.append([2, '2/3', 0, 0, 0, delta_3[a]])
    options.append([2, '1/2', 0, 0, 0, delta_4[a]])
    options.append([3, '1/3', 0, 0, 0, delta_5[a]])
    options.append([3, '1/2', 0, 0, 0, delta_6[a]])

    s = Settings(number_nodes = n, options_transmission=options, payload_size=50)
    results = Parallel(n_jobs=8) (delayed(run_sim)(s, seed = seed) for seed in range(0,loops))
    results_np=np.array(results)
    probability=np.mean(results_np[:, 0])/np.mean(results_np[:, 1])

    success_packets.append(np.mean(results_np[:, 0]))

    transmitted_packets.append(np.mean(results_np[:, 1]))
    payload_packets.append(np.mean(results_np[:, 2]))
    headers_packets.append(np.mean(results_np[:, 3]))
    packets_packets.append(np.mean(results_np[:, 4]))

    a=a+1
        
print(f"The simulation lasted {time.perf_counter()-start} seconds.")

df = pd.DataFrame({'Success': success_packets, 'Transmitted': transmitted_packets, 'Payload': payload_packets, 'Headers': headers_packets, 'Packets': packets_packets}, index = nNodes)
df.to_csv('data_v3\Allocation_Efficiency_Strategy_50bytes.csv', index=False)