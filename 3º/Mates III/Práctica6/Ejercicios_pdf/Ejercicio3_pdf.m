frecuencias = [14, 46, 58, 76, 68, 62, 48, 22, 6];
centros = [350, 450, 550, 650, 750, 850, 950, 1050, 1150];

%creamos el histograma usando bar con ancho 1 para que no haya huecos
figure('Name', 'Ejercicio 3: Tubos de radio');
bar(centros, frecuencias, 1);
title('Histograma de duración de tubos de radio');
xlabel('Duración (horas)');
ylabel('Número de tubos');