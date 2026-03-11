% clear all;
close all;

DR9_simulated_30b=table2array(CodeRate130b);
DR8_simulated_30b=table2array(CodeRate230b);
DR9_simulated_50b=table2array(CodeRate150b);
DR8_simulated_50b=table2array(CodeRate250b);
DSLRFHSS_simulated_30b=table2array(AllocationEfficiencyStrategy30bytes);
DSLRFHSS_simulated_50b=table2array(AllocationEfficiencyStrategy50bytes);

Devices=[1000, 20000, 40000, 60000, 80000, 100000, 120000, 140000, 160000, 180000, 200000];


Devices_theo_line=2500:1250:200000
Devices_theo=[1000, Devices_theo_line];
[ia ib] = ismember(Devices_theo,Devices);

lambda=900;
c=35;
header_duration=0.233472;
payload_duration=0.102400;
transceiver_wait = 0.006472;
Pt=0.1;

l=30;

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;
   [Ps_DR9_theor(i),...
          goodput_DR9_theor_30b(i),...
          Efficiency_DR9_theor_30b(i)] = theoretical_DR(number_nodes, 2, header_duration, 2/3, payload_duration, transceiver_wait, c, l, lambda, Pt);
end

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;
   [Ps_DR8_theor(i),...
          goodput_DR8_theor_30b(i),...
          Efficiency_DR8_theor_30b(i)] = theoretical_DR(number_nodes, 3, header_duration, 1/3, payload_duration, transceiver_wait, c, l, lambda, Pt);
end

l=50;

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;
   [Ps_DR9_theor(i),...
          goodput_DR9_theor_50b(i),...
          Efficiency_DR9_theor_50b(i)] = theoretical_DR(number_nodes, 2, header_duration, 2/3, payload_duration, transceiver_wait, c, l, lambda, Pt);
end

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;
   [Ps_DR8_theor(i),...
          goodput_DR8_theor_50b(i),...
          Efficiency_DR8_theor_50b(i)] = theoretical_DR(number_nodes, 3, header_duration, 1/3, payload_duration, transceiver_wait, c, l, lambda, Pt);
end

%% DS LR-FHSS
l=30;

CR=[5/6 2/3 2/3 1/2 1/3 1/2]
headers=[1 1 2 2 3 3];

probabilities=0:0.1:1;

delta_all=combinations(probabilities, probabilities, probabilities, probabilities, probabilities, probabilities);
indexes=table2array(sum(delta_all,2)==1);

delta_combinations=table2array(delta_all(indexes, :));
strategy=[];

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;

   P_success_allocation=[];
   Ps_combinations=[];

   for a=1:length(delta_combinations)

        [Ps_DSLRFHSS_loop(a),...
            Goodput_DSLRFHSS_loop(a),...
            Efficiency_DSLRFHSS_loop(a)] = theoretical_DS_LR_FHSS(number_nodes, headers, header_duration, CR, payload_duration, transceiver_wait, c, l, lambda, Pt, delta_combinations(a, :));

        
    end
    [val index]=max(Efficiency_DSLRFHSS_loop);
    Efficiency_DSLRFHSS_30b(i)=val;
    goodput_DSLRFHSS_theor(i)=Goodput_DSLRFHSS_loop(index);
    strategy=[strategy; delta_combinations(index, :)];
end

indexes_strategy_30b=strategy(ia', :)

%% Mixed
l=30;
CR=[5/6 1/3]
headers=[1 3];
probabilities=0:0.1:1;

delta_all=combinations(probabilities, probabilities);
indexes=table2array(sum(delta_all,2)==1);

delta_combinations=table2array(delta_all(indexes, :));
strategy=[];

delta_combinations=table2array(delta_all(indexes, :));
strategy_mixed=[];

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;

   P_success_allocation=[];
   Ps_mixed_loop=[];
   Goodput_mixed_loop=[];

    for a=1:length(delta_combinations)

        [Ps_DSLRFHSS_loop(a),...
            Goodput_mixed_loop(a),...
            Efficiency_mixed_loop(a)] = theoretical_DS_LR_FHSS(number_nodes, headers, header_duration, CR, payload_duration, transceiver_wait, c, l, lambda, Pt, delta_combinations(a, :));

        
    end
    [val index]=max(Efficiency_mixed_loop);
    Efficiency_mixed_30b_theor(i)=val;
    % goodput_mixed_theor(i)=Goodput_mixed_loop(index);
    strategy_mixed=[strategy_mixed; delta_combinations(index, :)];
end

indexes_strategy_mixed_30b=strategy_mixed(ia', :)

%% DS LR-FHSS
l=50;

CR=[5/6 2/3 2/3 1/2 1/3 1/2]
headers=[1 1 2 2 3 3];

probabilities=0:0.1:1;

delta_all=combinations(probabilities, probabilities, probabilities, probabilities, probabilities, probabilities);
indexes=table2array(sum(delta_all,2)==1);

delta_combinations=table2array(delta_all(indexes, :));
strategy=[];

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;

   P_success_allocation=[];
   Ps_combinations=[];

   for a=1:length(delta_combinations)

        [Ps_DSLRFHSS_loop(a),...
            Goodput_DSLRFHSS_loop(a),...
            Efficiency_DSLRFHSS_loop(a)] = theoretical_DS_LR_FHSS(number_nodes, headers, header_duration, CR, payload_duration, transceiver_wait, c, l, lambda, Pt, delta_combinations(a, :));

        
    end
    [val index]=max(Efficiency_DSLRFHSS_loop);
    Efficiency_DSLRFHSS_50b(i)=val;
    goodput_DSLRFHSS_theor(i)=Goodput_DSLRFHSS_loop(index);
    strategy=[strategy; delta_combinations(index, :)];
end

indexes_strategy_50b=strategy(ia', :)

%% Mixed
l=50;
CR=[5/6 1/3]
headers=[1 3];
probabilities=0:0.1:1;

delta_all=combinations(probabilities, probabilities);
indexes=table2array(sum(delta_all,2)==1);

delta_combinations=table2array(delta_all(indexes, :));
strategy=[];

delta_combinations=table2array(delta_all(indexes, :));
strategy_mixed=[];

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;

   P_success_allocation=[];
   Ps_mixed_loop=[];
   Goodput_mixed_loop=[];

    for a=1:length(delta_combinations)

        [Ps_DSLRFHSS_loop(a),...
            Goodput_mixed_loop(a),...
            Efficiency_mixed_loop(a)] = theoretical_DS_LR_FHSS(number_nodes, headers, header_duration, CR, payload_duration, transceiver_wait, c, l, lambda, Pt, delta_combinations(a, :));

        
    end
    [val index]=max(Efficiency_mixed_loop);
    Efficiency_mixed_50b_theor(i)=val;
    % goodput_mixed_theor(i)=Goodput_mixed_loop(index);
    strategy_mixed=[strategy_mixed; delta_combinations(index, :)];
end

indexes_strategy_mixed_50b=strategy_mixed(ia', :)

%% Figures
 figure (1);

Efficiency_DR9=DR9_simulated_30b(:, 3)./(Pt*(DR9_simulated_30b(:, 4)*header_duration+DR9_simulated_30b(:, 5)*payload_duration));
Efficiency_DR8=DR8_simulated_30b(:, 3)./(Pt*(DR8_simulated_30b(:, 4)*header_duration+DR8_simulated_30b(:, 5)*payload_duration));
Efficiency_DSLRFHSS=DSLRFHSS_simulated_30b(:, 3)./(Pt*(DSLRFHSS_simulated_30b(:, 4)*header_duration+DSLRFHSS_simulated_30b(:, 5)*payload_duration));

h=plot(Devices, Efficiency_DR9', 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
hold on;
grid on;
plot(Devices_theo, Efficiency_DR9_theor_30b, '-', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices, Efficiency_DR8', 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices_theo, Efficiency_DR8_theor_30b', '-', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices, Efficiency_DSLRFHSS, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices_theo, Efficiency_DSLRFHSS_30b, '-', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',7);
% plot(Devices, Efficiency_mixed_30b./3600, 'X', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',11);
plot(Devices_theo, Efficiency_mixed_30b_theor, '-', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',7);

plot_legend(1) = plot(inf, inf, 'o', 'LineWidth', 1.5, 'Color', [0 0.4470 0.7410], 'MarkerSize', 8, 'MarkerFaceColor', [0 0.4470 0.7410]);
plot_legend(2) = plot(inf, inf, 's', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
plot_legend(3) = plot(inf, inf, 'd', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250]);
plot_legend(4) = plot(inf, inf, 'X', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560]);
plot_legend(5) = plot(inf, inf, '-', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', 'k');
% plot_legend(6) = plot(inf, inf, '--', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', 'k');

l = legend(plot_legend, '$\mathrm{DR9}$', '$\mathrm{DR8}$', '$\mathrm{Proposed}$', '$\mathrm{Proposed\,with\,}\,\tilde{\Delta}$', 'Theoretical','Interpreter','LaTeX');
grid on;

ylabel('$\mathcal{E}\,\,\mathrm{[bytes/J]}$','Interpreter','LaTeX','Fontsize',14);
xlabel('$\mathrm{Devices}\,(\mathrm{M})$','Interpreter','LaTeX','Fontsize',14);

 ax = ancestor(h, 'axes')
 ax.XAxis.Exponent = 0
 ax.XAxis.TickLabelFormat = '%.0f'

%% 
figure (2);

Efficiency_DR9=DR9_simulated_50b(:, 3)./(Pt*(DR9_simulated_50b(:, 4)*header_duration+DR9_simulated_50b(:, 5)*payload_duration));
Efficiency_DR8=DR8_simulated_50b(:, 3)./(Pt*(DR8_simulated_50b(:, 4)*header_duration+DR8_simulated_50b(:, 5)*payload_duration));
Efficiency_DSLRFHSS=DSLRFHSS_simulated_50b(:, 3)./(Pt*(DSLRFHSS_simulated_50b(:, 4)*header_duration+DSLRFHSS_simulated_50b(:, 5)*payload_duration));

h=plot(Devices, Efficiency_DR9', 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
hold on;
grid on;
plot(Devices_theo, Efficiency_DR9_theor_50b, '-', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices, Efficiency_DR8', 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices_theo, Efficiency_DR8_theor_50b', '-', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices, Efficiency_DSLRFHSS, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices_theo, Efficiency_DSLRFHSS_50b, '-', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',7);
% plot(Devices, Efficiency_mixed_50b./3600, 'X', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',11);
plot(Devices_theo, Efficiency_mixed_50b_theor, '-', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',7);

grid on;
plot_legend(1) = plot(inf, inf, 'o', 'LineWidth', 1.5, 'Color', [0 0.4470 0.7410], 'MarkerSize', 8, 'MarkerFaceColor', [0 0.4470 0.7410]);
plot_legend(2) = plot(inf, inf, 's', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
plot_legend(3) = plot(inf, inf, 'd', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250]);
plot_legend(4) = plot(inf, inf, '*', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560]);
plot_legend(5) = plot(inf, inf, '-', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', 'k');

l = legend(plot_legend, '$\mathrm{DR9}$', '$\mathrm{DR8}$', '$\mathrm{Proposed}$', '$\mathrm{Proposed\,with\,}\,\tilde{\Delta}$', 'Theoretical','Interpreter','LaTeX');
grid on;
ylabel('$\mathcal{E}\,\,\mathrm{[bytes/J]}$','Interpreter','LaTeX','Fontsize',14);
xlabel('$\mathrm{Devices}\,(\mathrm{M})$','Interpreter','LaTeX','Fontsize',14);

 ax = ancestor(h, 'axes')
 ax.XAxis.Exponent = 0
 ax.XAxis.TickLabelFormat = '%.0f'