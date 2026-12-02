terremotos = [1.0, 8.3, 3.1, 1.1, 5.1, 1.2, 1.0, 4.1, 1.1, 4.0, 2.0, 1.9, 6.3, 1.4, 1.3, 3.3, 2.2, 2.3, 2.1, 2.1, 1.4, 2.7, 2.4, 3.0, 4.1, 5.0, 2.2, 1.2, 7.7, 1.5];
figure('Name', 'Ejercicio 6: Terremotos en California');

%diagrama de puntos
subplot(3, 1, 1);
plot(terremotos, '*');
title('Diagrama de Puntos');
ylabel('Escala Richter');

%diagrama de barras
subplot(3, 1, 2);
bar(terremotos);
title('Diagrama de Barras');
ylabel('Escala Richter');

%histograma
subplot(3, 1, 3);
hist(terremotos);
title('Histograma');
ylabel('Frecuencia');