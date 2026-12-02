med_A = [105, 124, 126, 134, 120, 119, 133, 142, 145, 170, 123, 108, 112, 132, 136, 156, 200];
med_R = [221, 227, 280, 261, 264, 238, 236, 240, 250, 230, 236, 240, 253, 273, 516, 256, 271];

%representación grafica de ambos histogramas
figure('Name', 'Ejercicio 4: Histograma Tmax Medicamentos');

subplot(2, 1, 1);
hist(med_A);
title('Histograma Tmax - Amantadina (A)');
xlabel('Tiempo (min)');
ylabel('Frecuencia');

subplot(2, 1, 2);
hist(med_R);
title('Histograma Tmax - Rimantadina (R)');
xlabel('Tiempo (min)');
ylabel('Frecuencia');