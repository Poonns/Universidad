%tension de ruptura de fibras
x = [20.8 20.6 21.0 20.9 19.9 20.2 19.8 19.6 10.9 21.1];

n = length(x);
M = mean(x);
sigma = 0.45; % Desviación típica poblacional conocida
alp = 0.01;   % Nivel de confianza del 99%

z = norminv(1 - alp/2, 0, 1);
ex_inf = M - z * sigma / sqrt(n);
ex_sup = M + z * sigma / sqrt(n);

disp(['IC al 99%: [', num2str(ex_inf), ', ', num2str(ex_sup), ']']);
