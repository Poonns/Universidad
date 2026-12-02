%velocidad de la luz (Michelson y Newcomb)
michelson = [850 740 900 1070 930 850 950 980 980 1000 980 930 650 760];
newcomb   = [883 816 778 796 682 711 611 599 1051 781 578 796 774 820 772];
niveles   = [0.90, 0.95, 0.99];

%calculos para Michelson 
n_m = length(michelson);
M_m = mean(michelson);
Sc_m = std(michelson);

disp('MICHELSON: ');
for conf = niveles
    alp = 1 - conf;
    t = tinv(1 - alp/2, n_m - 1);
    inf_m = M_m - t * Sc_m / sqrt(n_m);
    sup_m = M_m + t * Sc_m / sqrt(n_m);
    disp(['IC al ', num2str(conf*100), '%: [', num2str(inf_m), ', ', num2str(sup_m), ']']);
end
disp(' ');

% Cálculos para Newcomb (1882)
n_n = length(newcomb);
M_n = mean(newcomb);
Sc_n = std(newcomb);

disp('NEWCOMB: ');
for conf = niveles
    alp = 1 - conf;
    t = tinv(1 - alp/2, n_n - 1);
    inf_n = M_n - t * Sc_n / sqrt(n_n);
    sup_n = M_n + t * Sc_n / sqrt(n_n);
    disp(['IC al ', num2str(conf*100), '%: [', num2str(inf_n), ', ', num2str(sup_n), ']']);
end
