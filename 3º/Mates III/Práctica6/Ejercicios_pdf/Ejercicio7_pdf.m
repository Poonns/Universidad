richter = [1.0, 8.3, 3.1, 1.1, 5.1, 1.2, 1.0, 4.1, 1.1, 4.0, 2.0, 1.9, 6.3, 1.4, 1.3, 3.3, 2.2, 2.3, 2.1, 2.1, 1.4, 2.7, 2.4, 3.0, 4.1, 5.0, 2.2, 1.2, 7.7, 1.5];

Q = quantile(richter, [0.25, 0.50, 0.75]);

fprintf('--- TERREMOTOS: ESTADÍSTICOS ---\n\n');

fprintf('Media: %.4f\n', mean(richter));
fprintf('Mediana: %.4f\n', median(richter));
fprintf('Moda: %.4f\n', mode(richter));
fprintf('Varianza (poblacional): %.4f\n', var(richter, 1));
fprintf('Cuasivarianza (muestral): %.4f\n', var(richter));
fprintf('Desviación típica: %.4f\n', std(richter, 1));
fprintf('Rango: %.4f\n', range(richter));
fprintf('1er Cuartil (Q1): %.4f\n', Q(1));
fprintf('2º Cuartil (Q2): %.4f\n', Q(2));
fprintf('3er Cuartil (Q3): %.4f\n', Q(3));
fprintf('Rango Intercuartílico (IQR): %.4f\n', iqr(richter));