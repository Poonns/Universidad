%contaminacion en 25 ciudades
x = [0.42 0.06 0.88 0.40 0.90 0.38 0.78 0.71 0.57 0.66 0.48 0.35 0.16 0.11 0.29 0.79 0.82 0.30 0.23 0.01 0.41 0.09 0.09 0.22 0.08];

n = length(x);
M = mean(x);
Sc = std(x); %cuasidesviación tipica muestral

for conf = [0.90, 0.95]
    alp = 1 - conf;
    t = tinv(1 - alp/2, n - 1);
    ex_inf = M - t * Sc / sqrt(n);
    ex_sup = M + t * Sc / sqrt(n);
    disp(['IC al ', num2str(conf*100), '%: [', num2str(ex_inf), ', ', num2str(ex_sup), ']']);
end
