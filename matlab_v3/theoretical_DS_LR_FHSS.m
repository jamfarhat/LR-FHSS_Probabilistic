function [PacketSuccessProbability,...
          Goodput,...
          Efficiency, ...
          Ps_combinations] = theoretical_DS_LR_FHSS(devices, headers, header_duration, CR, payload_duration, transceiver_wait, c, l, lambda, Pt, delta)
%==========================================================================

%==========================================================================
f=ceil((l+3)./(6.*CR));
threshold=ceil(f.*CR);

headers_average=(sum(delta.*headers));
f_average=(sum(delta.*f));

u_H=(devices*headers_average)./lambda;
u_F = (devices*f_average)./lambda;
A_H=max(1, u_H*2*header_duration+u_F*(header_duration+payload_duration));

P_H_distributed = 1 - (1-(1-(1/c)).^(A_H-1)).^headers;

A_F = max(1, u_F*2*payload_duration + u_H*(header_duration+payload_duration));
p_F = (1-(1/c)).^(A_F-1);

P_F_distributed=[];

for(loop_comb=1:length(f))
   aux=0;
   for k=1:threshold(loop_comb)
       loop=k-1;
       aux=aux+nchoosek(f(loop_comb), loop)*(p_F^loop)*(1-p_F)^(f(loop_comb)-loop);
   end
   P_F_distributed(loop_comb) = 1 - aux;
end

CalcPs=(P_H_distributed.*P_F_distributed).*(delta>0);        
PacketSuccessProbability=sum(CalcPs.*delta);

Goodput=(PacketSuccessProbability*l*devices*(1/lambda));
Efficiency=Goodput/(Pt*(((devices)*(1/lambda))*(headers_average*header_duration+f_average*payload_duration)));
Ps_combinations=P_H_distributed.*P_F_distributed;

end