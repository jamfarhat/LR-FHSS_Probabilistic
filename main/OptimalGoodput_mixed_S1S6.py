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
loops = 12

loops = 10

#A vector containing optimal combination of headers and code rates for each number of devices. The last parameters represent the payload and threshold. 
    #If the value is zero, it is computed internally within the Setting class.
    # [0] - Header
    # [1] - Code
    # [2] - payload
    # [3] - threshold
    # [4] - time on air
    # [5] - probability of choice



#delta_1=[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1]
#delta_2=[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0]

#delta_1=[0, 0, 0, 0, 0, 0, 0, 0, 0, 0.33, 0.33, 0.33, 0.33, 0.67, 0.67, 0.67, 0.67, 0.67, 0.67, 0.67, 0.67]
#delta_2=[1, 1, 1, 1, 1, 1, 1, 1, 1, 0.67, 0.67, 0.67, 0.67, 0.33, 0.33, 0.33, 0.33, 0.33, 0.33, 0.33, 0.33]

#delta_1=[0, 0, 0, 0, 0, 0, 0, 0, 0.1429, 0.2857, 0.2857, 0.4286, 0.4286, 0.5714, 0.5714, 0.5714, 0.7143, 0.7143, 0.7143, 0.7143, 0.7143]
#delta_2=[1, 1, 1, 1, 1, 1, 1, 1, 0.8571, 0.7143, 0.7143, 0.5714, 0.5714, 0.4286, 0.4286, 0.4286, 0.2857, 0.2857, 0.2857, 0.2857, 0.2857]

delta_1=[0, 0, 0, 0, 0, 0, 0, 0, 0.0870, 0.2278, 0.3372, 0.4252, 0.4956, 0.5533, 0.6012, 0.6413, 0.6745, 0.7038, 0.7283, 0.7498, 0.7683]
delta_2=[1, 1, 1, 1, 1, 1, 1, 1, 0.9130, 0.7722, 0.6628, 0.5748, 0.5044, 0.4467, 0.3988, 0.3587, 0.3255, 0.2962, 0.2717, 0.2502, 0.2317]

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
    options.append([3, '1/3', 0, 0, 0, delta_2[a]])

    s = Settings(number_nodes = n, options_transmission=options)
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
df.to_csv('data_v3\MixedS1S6.csv', index=False)