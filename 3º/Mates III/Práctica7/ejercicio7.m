clear; clc;

n = 72;     
p = 0.92;

[media, varianza] = binostat(n, p);

prob_a = binopdf(60, n, p);

prob_b = binocdf(59, n, p);

fprintf('Media esperada: %.2f muestras | Varianza: %.4f\n', media, varianza);
fprintf('a) P(X = 60) = %.6f (%.2f%%)\n', prob_a, prob_a * 100);
fprintf('b) P(X < 60) = %.6f (%.2f%%)\n', prob_b, prob_b * 100);