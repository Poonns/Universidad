cadmio = [0.044, 0.030, 0.030, 0.040, 0.045, 0.042, 0.055, 0.037, 0.060, 0.047, 0.051, 0.052, 0.044, 0.046, 0.020, 0.039, 0.039, 0.039, 0.057, 0.062, 0.062, 0.070, 0.061, 0.054, 0.042, 0.051, 0.066, 0.052, 0.049, 0.050, 0.056, 0.061, 0.061, 0.058, 0.053];

%ventana para las 3 gráficas
figure('Name', 'Ejercicio 2: Exposición al cadmio');

%diagrama de puntos
subplot(3, 1, 1);
plot(cadmio, '*');
title('Diagrama de Puntos');
ylabel('mg/m^3');

%diagrama de barras
subplot(3, 1, 2);
bar(cadmio);
title('Diagrama de Barras');
ylabel('mg/m^3');

%histograma
subplot(3, 1, 3);
hist(cadmio);
title('Histograma');
ylabel('Frecuencia');