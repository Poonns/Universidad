nitrato = [0.51, 0.51, 0.51, 0.50, 0.51, 0.49, 0.52, 0.53, 0.50, 0.47,0.51, 0.52, 0.53, 0.48, 0.49, 0.50, 0.52, 0.49, 0.49, 0.50, 0.49, 0.48, 0.46, 0.49, 0.49, 0.48, 0.49, 0.49, 0.51, 0.47, 0.51, 0.51, 0.51, 0.48, 0.50, 0.47, 0.50, 0.51, 0.49, 0.48, 0.51, 0.50, 0.50, 0.53, 0.52, 0.52, 0.50, 0.50, 0.51, 0.51];

%unica ventana para las 3 gráficas
figure('Name', 'Ejercicio 1: Ion Nitrato');

%diagrama de puntos
subplot(3, 1, 1);
plot(nitrato, '*');
title('Diagrama de Puntos');
ylabel('Concentración');

%diagrama de barras
subplot(3, 1, 2);
bar(nitrato);
title('Diagrama de Barras');
ylabel('Concentración');

%histograma
subplot(3, 1, 3);
hist(nitrato);
title('Histograma');
ylabel('Frecuencia');