import numpy as np
import warnings
from lrfhss.traffic import *
import inspect


class Settings():
    def __init__(self, number_nodes=80000//8, simulation_time=60*60, payload_size = 10, 
                 #headers = 3, code = '1/3', payloads = None, threshold = None, 
                 options_transmission=None,
                 header_duration = 0.233472, payload_duration = 0.1024,
                 traffic_class = Exponential_Traffic, traffic_param = {'average_interval': 900}, transceiver_wait = 0, obw = 35, base='core', window_size = 2, window_step = 0.5):
        
        self.number_nodes = number_nodes
        self.simulation_time = simulation_time
        self.payload_size = payload_size
        self.header_duration = header_duration
        self.payload_duration = payload_duration
        self.transceiver_wait = transceiver_wait
        self.obw = obw
        self.base = base
        self.window_size = window_size
        self.window_step = window_step

        if(options_transmission==None):
            warnings.warn(f'Using an empty combination of code_header_option matrix.')
            exit(1)

        total_probability=sum([sub[5] for sub in options_transmission])
        zero_options_probability=sum([1 for sub in options_transmission if sub[5]==0])

        if(total_probability>1.0):
            warnings.warn(f'Sum of probabilities associated with code_header_option higher than one.')
            exit(1)
        
        probability_residual=1-total_probability
        if(probability_residual>0.0):
            probability_residual_nodes=round(probability_residual/zero_options_probability, 5)
        else: 
            probability_residual_nodes=0

        for i in range(0, len(options_transmission)):
            code_loop=options_transmission[i][1]
            payload_loop=options_transmission[i][2]
            threshold_loop=options_transmission[i][3]
            probability_loop=options_transmission[i][5]

            if not (payload_loop) or not (threshold_loop):
                if code_loop == '1/3':
                    if not payload_loop:
                        options_transmission[i][2]=np.ceil((payload_size+3)/2).astype('int')
                    if not threshold_loop:
                        options_transmission[i][3]=np.ceil(options_transmission[i][2]/3).astype('int')
                elif code_loop == '2/3':
                    if not payload_loop:
                        options_transmission[i][2]=np.ceil((payload_size+3)/4).astype('int')
                    if not threshold_loop:
                        options_transmission[i][3]=np.ceil((2*options_transmission[i][2])/3).astype('int')
                elif code_loop == '5/6':
                    if not payload_loop:
                        options_transmission[i][2]=np.ceil((payload_size+3)/5).astype('int')
                    if not threshold_loop:
                        options_transmission[i][3]=np.ceil((5*options_transmission[i][2])/6).astype('int')
                elif code_loop == '1/2':
                    if not payload_loop:
                        options_transmission[i][2]=np.ceil((payload_size+3)/3).astype('int')
                    if not threshold_loop:
                        options_transmission[i][3]=np.ceil((options_transmission[i][2])/2).astype('int')
                else:
                    warnings.warn(f'code = {code_loop} is not a valid input. Using 1/3 instead.')
                    if not payload_loop:
                        options_transmission[i][2]=np.ceil((payload_size+3)/2).astype('int')
                    if not threshold_loop:
                        options_transmission[i][3]=np.ceil(options_transmission[i][2]/3).astype('int')

            options_transmission[i][4]=self.header_duration*options_transmission[i][0] + self.payload_duration*options_transmission[i][2] + self.transceiver_wait

            if probability_residual_nodes>0:
                options_transmission[i][5]=probability_residual_nodes
        
        self.options_transmission=options_transmission

        if not issubclass(traffic_class, Traffic):
            warnings.warn(f'Using an invalid traffic class.')
            exit(1)

        self.traffic_generator = traffic_class(traffic_param);
