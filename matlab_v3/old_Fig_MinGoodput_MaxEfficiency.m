% clear all;
close all;

h1=table2array(CodeRate1);
h2=table2array(CodeRate2);
Allocation_Strategy1=table2array(AllocationEfficiencyMinimalGoodputStrategy);

Devices=[1000, 15214, 29428, 43642, 57857, 72071, 86285, 100500, 114714, 128928, 143142, 157357, 171571, 185785, 200000];

average_interval=900;
b=10;

header_duration=0.233472;
payload_duration=0.102400;
transceiver_wait = 0.006472;

obw=35;
 
Efficiency_h1=h1(:, 3)./(h1(:, 4)*header_duration+h1(:, 5)*payload_duration);
Efficiency_h2=h2(:, 3)./(h2(:, 4)*header_duration+h2(:, 5)*payload_duration);
Efficiency_allocation2=Allocation_Strategy1(:, 3)./(Allocation_Strategy1(:, 4)*header_duration+Allocation_Strategy1(:, 5)*payload_duration);

% %% optimal values

MinimumAcceptableGoodput=max(h1(:, 3), h2(:, 3))';

f=[3 4 5 7 5];
headers=[1 1 2 3 3];
threshold=[3 3 3 3 3];

probabilities=0:0.025:1;

options_combinations_all=combinations(probabilities, probabilities, probabilities, probabilities, probabilities);
indexes=table2array(sum(options_combinations_all,2)==1);

options_combinations=table2array(options_combinations_all(indexes, :));
strategy=[];

for i=1:length(Devices)
   number_nodes=Devices(i)/8;
   P_success_allocation=[];
   for a=1:length(options_combinations)
        scenario=options_combinations(a, :).*number_nodes;
        headers_average=(sum(options_combinations(a, :).*headers));
        f_average=(sum(options_combinations(a, :).*f));

        u_H=(number_nodes*headers_average)./average_interval;
        u_F = (number_nodes*f_average)./average_interval;
        A_H=u_H*2*header_duration+u_F*(header_duration+payload_duration+transceiver_wait);

        P_H_distributed = 1 - (1-(1-(1/obw)).^(A_H-1)).^headers;

        A_F = u_F*2*payload_duration + u_H*(header_duration+payload_duration+transceiver_wait);
        p_F = (1-(1/obw)).^(A_F-1);

        % range = 1:1:3;
        P_F_distributed=[];
        for(loop_comb=1:5)
           aux=0;
           for k=1:threshold(loop_comb)
               loop=k-1;
               aux=aux+nchoosek(f(loop_comb), loop)*(p_F^loop)*(1-p_F)^(f(loop_comb)-loop);
           end
           P_F_distributed(loop_comb) = 1 - aux;
        end

        outage_distributed=(P_H_distributed.*P_F_distributed).*(options_combinations(a, :)>0);
        P_success_allocation(a)=sum(outage_distributed.*options_combinations(a, :));

        if(P_success_allocation(a)>1)
            P_success_allocation(a)=1;
        end

        EfficiencyAllocation(a)=(P_success_allocation(a)*b*(number_nodes)*(1/average_interval)*3600)/(((number_nodes)*(1/average_interval)*3600)*(headers_average*header_duration+f_average*payload_duration));
        GoodputAllocation(a)=(P_success_allocation(a)*b*(number_nodes)*(1/average_interval)*3600);
   end

   RestrictedEfficiency=EfficiencyAllocation.*(GoodputAllocation>MinimumAcceptableGoodput(i));
   [val index]=max(RestrictedEfficiency);
   if(isempty(val))
        [val index]=max(GoodputAllocation(a));
        Efficiency_allocation(i)=EfficiencyAllocation(index);
        strategy=[strategy; options_combinations(index, :)];
   else
        Efficiency_allocation(i)=val;
        strategy=[strategy; options_combinations(index, :)];
   end
end
%%
figure (1);

h=plot(Devices, Efficiency_h1', 'o-', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
hold on;
grid on;
plot(Devices, Efficiency_h2', 's-', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices, Efficiency_allocation2, 'd-', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',7);

grid on;
legend('H=2 - CR=2/3', 'H=3 - CR=1/3',  'DS LR-FHSS');
grid on;
ylabel('$\mathcal{E}$','Interpreter','LaTeX','Fontsize',14);
xlabel('$\mathrm{Devices}\,(\mathrm{M})$','Interpreter','LaTeX','Fontsize',14);

 ax = ancestor(h, 'axes')
 ax.XAxis.Exponent = 0
 ax.XAxis.TickLabelFormat = '%.0f'

 xlim([0 200000])