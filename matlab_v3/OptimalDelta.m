% clear all; close all;

headerS1=1;
headerS6=3;
crS1=5/6;
crS6=1/3;
l=50;
c=35;
tH=0.233472; 
tF=0.102400;
lambda=1/900;
Pt=0.01;

FrameSetupS1 = ceil((l + 3)/(6*crS1));
FrameSetupS6 = ceil((l + 3)/(6*crS6));

thresholdS1=ceil(FrameSetupS1.*crS1);
thresholdS6=ceil(FrameSetupS6.*crS6);

syms M alfa;

headers_average = alfa*headerS1 + (1 - alfa)*headerS6;
f_average = alfa*FrameSetupS1 + (1 - alfa)*FrameSetupS6;

u_H=(M*headers_average*lambda);
u_F =(M*f_average*lambda);

A_H=u_H*2*tH+u_F*(tH+tF);
P_H_distributed = 1 - (1-(1-(1/c)).^(A_H-1)).^headers_average;

PhkS1 = 1 - (1-(1-(1/c)).^(A_H-1)).^headerS1;
PhkS6 = 1 - (1-(1-(1/c)).^(A_H-1)).^headerS6;

A_F = u_F*2*tF + u_H*(tH+tF);
p_F = (1-(1/c)).^(A_F-1);

aux=0;
for k=1:thresholdS1
   loop=k-1;
   aux=aux+nchoosek(FrameSetupS1, loop)*(p_F^loop)*(1-p_F)^(FrameSetupS1-loop);
end
PmukS1 = 1 - aux;

aux=0;
for k=1:thresholdS6
   loop=k-1;
   aux=aux+nchoosek(FrameSetupS6, loop)*(p_F^loop)*(1-p_F)^(FrameSetupS6-loop);
end
PmukS6 = 1 - aux;

Ps = alfa*(PhkS1*PmukS1) + (1 - alfa)*(PhkS6*PmukS6);
GoodputSolve=M*l*lambda*Ps;

EfficiencySolve=GoodputSolve/(Pt*(((M)*(1/lambda))*(headers_average*tH+f_average*tF)));

Devices_theo=[1:5000:200000]./8;

alfa_theo=0:0.05:1;
%%
figure(1)
GoodputSolve_devices=subs(GoodputSolve, alfa, alfa_theo);
GoodputSolve_devices_alfa=subs(GoodputSolve_devices', M, Devices_theo);

hSurface =surf(Devices_theo, alfa_theo, double(GoodputSolve_devices_alfa));
set(hSurface,'FaceColor',[1 0 0],'FaceAlpha',1);
hold on;

figure(3)
EfficiencySolve_devices=subs(EfficiencySolve, alfa, alfa_theo);
EfficiencySolve_devices_alfa=subs(EfficiencySolve_devices', M, Devices_theo);

hSurface =surf(Devices_theo, alfa_theo, double(EfficiencySolve_devices_alfa));
set(hSurface,'FaceColor',[1 0 0],'FaceAlpha',1);
hold on;

%% 

Devices_theo=[1:5000:100000]./8;
alfa_theo=0:0.025:1;

headers=[headerS1 headerS6];
CR=[crS1 crS6];

Ps_calc=[];
Goodput_calc=[];
Efficiency_calc=[];
for(ii=1:length(alfa_theo))
    for(ii2=1:length(Devices_theo))
        [Ps_loop(ii2),...
         Goodput_loop(ii2),...
         Efficiency_loop(ii2)] = theoretical_DS_LR_FHSS(Devices_theo(ii2), headers, tH, CR, tF, 0, c, l, 1/lambda, Pt, [alfa_theo(ii) (1-alfa_theo(ii))]);
    end
    Ps_calc=[Ps_calc; Ps_loop];
    Goodput_calc=[Goodput_calc; Goodput_loop];
    Efficiency_calc=[Efficiency_calc; Efficiency_loop];
end

figure(2)

hSurface =surf(Devices_theo, alfa_theo, Goodput_calc);
set(hSurface,'FaceColor',[1 0 0],'FaceAlpha',1);
zlabel('$\mathrm{Goodput}\,\,\mathrm{[bytes/s]}$','Interpreter','LaTeX');
xlabel('$\mathrm{Devices}\,(\mathrm{M})$','Interpreter','LaTeX');
ylabel('$\alpha$','Interpreter','LaTeX');
hold on;

figure(4)

hSurface =surf(Devices_theo, alfa_theo, Efficiency_calc);
set(hSurface,'FaceColor',[1 0 0],'FaceAlpha',1);
zlabel('$\mathcal{E}\,\,\mathrm{[bytes/J]}$','Interpreter','LaTeX');
xlabel('$\mathrm{Devices}\,(\mathrm{M})$','Interpreter','LaTeX');
ylabel('$\alpha$','Interpreter','LaTeX');
hold on;