clear; clc;

t_limite = 34;  

% Itinerario A:
mu_A = 27;
sigma_A = 5;
prob_A = normcdf(t_limite, mu_A, sigma_A);

% Itinerario B:
mu_B = 30;
sigma_B = 2;
prob_B = normcdf(t_limite, mu_B, sigma_B);

fprintf('Probabilidad de llegar en <= %d minutos:\n', t_limite);
fprintf('Itinerario A: %.6f (%.2f%%)\n', prob_A, prob_A * 100);
fprintf('Itinerario B: %.6f (%.2f%%)\n', prob_B, prob_B * 100);

if prob_B > prob_A
    fprintf('Decisión: Conviene utilizar el itinerario B.\n');
else
    fprintf('Decisión: Conviene utilizar el itinerario A.\n');
end