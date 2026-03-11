% clear all;
close all;

DR9_simulated=table2array(CodeRate1);
DR8_simulated=table2array(CodeRate2);
mixed_simulated=table2array(MixedS1S6efficiency);
DSLRFHSS_simulated=table2array(AllocationEfficiencyStrategy);
DSLRFHSS_MaxGoodputsimulated=table2array(AllocationMaxPacketsStrategy);

mixed_simulated_1b=table2array(MixedS1S6sigma1Efficiency);
mixed_simulated_2b=table2array(MixedS1S6sigma2Efficiency);
mixed_simulated_3b=table2array(MixedS1S6sigma3Efficiency);
%%

Devices=[1000, 10000, 20000, 30000, 40000, 50000, 60000, 70000, 80000, 90000, 100000, ...
    110000, 120000, 130000, 140000, 150000, 160000, 170000, 180000, 190000, 200000];

Devices_theo_line=2500:1250:200000
Devices_theo=[1000, Devices_theo_line];

[ia ib] = ismember(Devices_theo,Devices);

lambda=900;
l=10;
c=35;
header_duration=0.233472;
payload_duration=0.102400;
transceiver_wait = 0.006472;
Pt=0.1;

goodput_DR9=DR9_simulated(:, 3)';
goodput_DR8=DR8_simulated(:, 3)';
% goodput_S1S6=mixed_simulated(:, 3)';
goodput_DSLRFHSS=DSLRFHSS_simulated(:, 3)';
 
Efficiency_DR9=DR9_simulated(:, 3)./(Pt*(DR9_simulated(:, 4)*header_duration+DR9_simulated(:, 5)*payload_duration));
Efficiency_DR8=DR8_simulated(:, 3)./(Pt*(DR8_simulated(:, 4)*header_duration+DR8_simulated(:, 5)*payload_duration));
% Efficiency_S1S6=mixed_simulated(:, 3)./(Pt*(mixed_simulated(:, 4)*header_duration+mixed_simulated(:, 5)*payload_duration));
Efficiency_DSLRFHSS=DSLRFHSS_simulated(:, 3)./(Pt*(DSLRFHSS_simulated(:, 4)*header_duration+DSLRFHSS_simulated(:, 5)*payload_duration));
Efficiency_DSLRFHSS_MaxGoodput=DSLRFHSS_MaxGoodputsimulated(:, 3)./(Pt*(DSLRFHSS_MaxGoodputsimulated(:, 4)*header_duration+DSLRFHSS_MaxGoodputsimulated(:, 5)*payload_duration));

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;
   [Ps_DR9_theor,...
          goodput_DR9_theor(i),...
          Efficiency_DR9_theor(i)] = theoretical_DR(number_nodes, 2, header_duration, 2/3, payload_duration, transceiver_wait, c, l, lambda, Pt);
end

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;
   [Ps_DR8_theor,...
          goodput_DR8_theor(i),...
          Efficiency_DR8_theor(i)] = theoretical_DR(number_nodes, 3, header_duration, 1/3, payload_duration, transceiver_wait, c, l, lambda, Pt);
end


%% DS LR-FHSS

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
    Efficiency_DSLRFHSS_theor(i)=val;
    goodput_DSLRFHSS_theor(i)=Goodput_DSLRFHSS_loop(index);
    strategy=[strategy; delta_combinations(index, :)];
end

indexes_strategy=strategy(ia', :)

%% Mixed
CR=[5/6 1/3]
headers=[1 3];

alfa=1:1:3;
alfa=[alfa 10];
quantization=1./((2.^alfa)-1);
Efficiency_mixed_qlevels=[];
clear Goodput_mixed_loop;
for(qlevels=1:length(quantization))
    probabilities=0:quantization(qlevels):1;

    delta_all=combinations(probabilities, probabilities);
    indexes=table2array(sum(delta_all,2)==1);
    
    delta_combinations=table2array(delta_all(indexes, :));
    strategy_mixed=[];
    
    for i=1:length(Devices_theo)
       number_nodes=Devices_theo(i)/8;
    
       P_success_allocation=[];
       Ps_combinations=[];
    
       for a=1:length(delta_combinations)
    
            [Ps_mixed_loop(a),...
                Goodput_mixed_loop(a),...
                Efficiency_mixed_loop(a)] = theoretical_DS_LR_FHSS(number_nodes, headers, header_duration, CR, payload_duration, transceiver_wait, c, l, lambda, Pt, delta_combinations(a, :));
    
            
        end
        [val index]=max(Efficiency_mixed_loop);
        Efficiency_mixed_theor(i)=val;
        % goodput_mixed_theor(i)=Goodput_mixed_loop(index);
        strategy_mixed=[strategy_mixed; delta_combinations(index, :)];
    end
    Efficiency_mixed_qlevels=[Efficiency_mixed_qlevels; Efficiency_mixed_theor];
    strategy_mixed(ia', :)
end    

%% DS LR-FHSS
CR=[5/6 2/3 2/3 1/2 1/3 1/2]
headers=[1 1 2 2 3 3];

probabilities=0:0.1:1;

delta_all=combinations(probabilities, probabilities, probabilities, probabilities, probabilities, probabilities);
indexes=table2array(sum(delta_all,2)==1);

delta_combinations=table2array(delta_all(indexes, :));
strategy=[];
Strategy_Ps=[];

for i=1:length(Devices_theo)
   number_nodes=Devices_theo(i)/8;

   P_success_allocation=[];

   for a=1:length(delta_combinations)

        [Ps_DSLRFHSS_loop(a),...
            Goodput_loop(a),...
            Efficiency_loop(a), ...
            Ps_combinations] = theoretical_DS_LR_FHSS(number_nodes, headers, header_duration, CR, payload_duration, transceiver_wait, c, l, lambda, Pt, delta_combinations(a, :));

        P_success_allocation=[P_success_allocation; Ps_combinations];
    end
    [val index]=max(Goodput_loop);
    % Goodput_loop_DSLRFHSS_theor(i)=val;
    Efficiency_DSLRFHSS_MaxGoodput_theor(i)=Efficiency_loop(index);
    % strategy=[strategy; delta_combinations(index, :)];
    % Strategy_Ps=[Strategy_Ps; P_success_allocation(index, :)];
end
%%
figure (1);

set(gcf, 'Units', 'centimeters');
afFigurePosition = [5 5 16 9]; % [pos_x pos_y width_x width_y]
set(gcf, 'Position', afFigurePosition); % [left bottom width height]

h=plot(Devices./1000, Efficiency_DR9, 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
hold on;
grid on;
plot(Devices_theo./1000, Efficiency_DR9_theor, '-', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices./1000, Efficiency_DR8, 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices_theo./1000, Efficiency_DR8_theor, '-', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices./1000, Efficiency_DSLRFHSS, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices_theo./1000, Efficiency_DSLRFHSS_theor, '-', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices./1000, Efficiency_DSLRFHSS_MaxGoodput, '>', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices_theo./1000, smooth(Efficiency_DSLRFHSS_MaxGoodput_theor), '-', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',8);

% plot(Devices, Efficiency_S1S6, 'X', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',7);
% plot(Devices_theo, Efficiency_mixed_theor, '-', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',7);

grid on;
plot_legend(1) = plot(inf, inf, 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'MarkerSize',8);
plot_legend(2) = plot(inf, inf, 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'MarkerSize',8);
% plot_legend(3) = plot(inf, inf, '*', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560]);
plot_legend(3) = plot(inf, inf, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'MarkerSize',8);
plot_legend(4) = plot(inf, inf, '>', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'MarkerSize',8);
plot_legend(5) = plot(inf, inf, '-', 'Color', 'k');

l = legend(plot_legend, 'DR9', 'DR8', 'Proposed opt. for $\mathcal{E}$', 'Proposed opt. for $\mathcal{G}$', 'Theoretical','Interpreter','LaTeX','Fontsize', 12);
grid on;
ylabel('$\mathrm{Energy}\,\,\mathrm{efficiency}\,\,\mathcal{E}\,\,\mathrm{[bytes/J]}$','Interpreter','LaTeX','Fontsize',14);
xlabel('$\mathrm{Devices}\,{M}$','Interpreter','LaTeX','Fontsize',14);

ax = ancestor(h, 'axes')
ax.XAxis.Exponent = 0
ax.XAxis.TickLabelFormat = '%.0fk'

 xlim([0 200])

%% 
TotalFragments_DR9=DR9_simulated(:, 4)*header_duration+DR9_simulated(:, 5)*payload_duration;
TotalFragments_DR8=DR8_simulated(:, 4)*header_duration+DR8_simulated(:, 5)*payload_duration;
TotalFragments_DS_LRFHSS=DSLRFHSS_simulated(:, 4)*header_duration+DSLRFHSS_simulated(:, 5)*payload_duration;

% TotalFragments_DS_LRFHSS_theo=(Devices.*(1/average_interval).*(sum(strategy.*headers,2)'*2.3+sum(strategy.*f,2)'))/8;

figure (2);
h=bar(Devices, ...
      [TotalFragments_DR9./3600 TotalFragments_DR8./3600 TotalFragments_DS_LRFHSS./3600]', 'group');

hold on;
set(h(1), 'FaceColor', [0 0.4470 0.7410], 'LineStyle', '-');
set(h(2), 'FaceColor', [0.8500 0.3250 0.0980], 'LineStyle', '-');
set(h(3), 'FaceColor', [0.9290 0.6940 0.1250], 'LineStyle', '-');
grid on;
legend('DR9', 'DR8', 'DS LR-FHSS');
grid on;
ylabel('$\mathrm{Total\,\,ToA}\,\,\mathrm{[s]}$','Interpreter','LaTeX','Fontsize',14);
xlabel('$\mathrm{Devices}\,(\mathrm{M})$','Interpreter','LaTeX','Fontsize',14);

str = compose("%d", Devices);
xticklabels(str)

t = yticks;
str = compose("%d", t);
yticklabels(str)

 %% Figures
figure(5);

set(gcf, 'Units', 'centimeters');
afFigurePosition = [5 5 16 9]; % [pos_x pos_y width_x width_y]
set(gcf, 'Position', afFigurePosition); % [left bottom width height]

h=plot(Devices, goodput_DR9./3600, 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
hold on;
grid on;
plot(Devices_theo, goodput_DR9_theor, '-', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices, goodput_DR8/3600, 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices_theo, goodput_DR8_theor, '-', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices, goodput_DSLRFHSS/3600, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',7);
plot(Devices_theo, smooth(goodput_DSLRFHSS_theor), '-', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',7);
% plot(Devices, goodput_S1S6/3600, 'X', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',7);
% plot(Devices_theo, goodput_mixed_theor, '-', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',7);

plot_legend(1) = plot(inf, inf, 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410]);
plot_legend(2) = plot(inf, inf, 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
plot_legend(3) = plot(inf, inf, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250]);
% plot_legend(4) = plot(inf, inf, 'X', 'LineWidth', 1.5, 'MarkerSize', 8, 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560]);
plot_legend(4) = plot(inf, inf, '-', 'Color', 'k');

l = legend(plot_legend, '$\mathrm{DR9}$', '$\mathrm{DR8}$', '$\mathrm{Proposed}$', 'Theoretical','Interpreter','LaTeX','Fontsize',13);
grid on;
ylabel('$\mathcal{G}\,\,\mathrm{[bytes/s]}$','Interpreter','LaTeX','Fontsize',13);
xlabel('$\mathrm{Devices}\,(\mathrm{M})$','Interpreter','LaTeX','Fontsize',13);

 ax = ancestor(h, 'axes')
 ax.XAxis.Exponent = 0
 ax.XAxis.TickLabelFormat = '%.0f'
 % set(gca,'FontSize',20)



 %% Figures
Efficiency_mixed_1b=mixed_simulated_1b(:, 3)./(Pt*(mixed_simulated_1b(:, 4)*header_duration+mixed_simulated_1b(:, 5)*payload_duration));
Efficiency_mixed_2b=mixed_simulated_2b(:, 3)./(Pt*(mixed_simulated_2b(:, 4)*header_duration+mixed_simulated_2b(:, 5)*payload_duration));
Efficiency_mixed_3b=mixed_simulated_3b(:, 3)./(Pt*(mixed_simulated_3b(:, 4)*header_duration+mixed_simulated_3b(:, 5)*payload_duration));

figure;
set(gcf, 'Units', 'centimeters');
afFigurePosition = [5 5 16 9]; % [pos_x pos_y width_x width_y]
set(gcf, 'Position', afFigurePosition); % [left bottom width height]

h=plot(Devices_theo./1000, Efficiency_DSLRFHSS_theor, '-', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',8);
hold on;
grid on;
plot(Devices./1000, Efficiency_DSLRFHSS, 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices_theo./1000, Efficiency_mixed_qlevels(3, :), '-', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices./1000, Efficiency_mixed_3b, 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices_theo./1000, Efficiency_mixed_qlevels(2, :), '-', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices./1000, Efficiency_mixed_2b, 'v', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices_theo./1000, Efficiency_mixed_qlevels(1, :), '-', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',8);
plot(Devices./1000, Efficiency_mixed_1b, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, 'MarkerSize',8);


plot_legend(1) = plot(inf, inf, 'o', 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410], 'MarkerSize',8);
plot_legend(2) = plot(inf, inf, 's', 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'MarkerSize',8);
plot_legend(3) = plot(inf, inf, 'v', 'Color', [0.4940 0.1840 0.5560], 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'MarkerSize',8);
plot_legend(4) = plot(inf, inf, 'd', 'Color', [0.9290 0.6940 0.1250], 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'MarkerSize',8);
plot_legend(5) = plot(inf, inf, '-', 'Color', 'k');

l = legend(plot_legend, '$\Delta$', '$\tilde{\Delta}\,-\,b=3$', ...
    '$\tilde{\Delta}\,-\,b=2$', '$\tilde{\Delta}\,-\,b=1$', ...
    'Theoretical','Interpreter','LaTeX','Fontsize',13);

grid on;
ylabel('$\mathrm{Energy}\,\,\mathrm{efficiency}\,\,\mathcal{E}\,\,\mathrm{[bytes/J]}$','Interpreter','LaTeX','Fontsize',14);
xlabel('$\mathrm{Devices}\,{M}$','Interpreter','LaTeX','Fontsize',14);

ax = ancestor(h, 'axes')
ax.XAxis.Exponent = 0
ax.XAxis.TickLabelFormat = '%.0fk'

xlim([0 200])
