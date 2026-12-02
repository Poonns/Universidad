selenio = [0.07, 0.07, 0.08, 0.07, 0.07, 0.08, 0.08, 0.09, 0.08];

%calculo de parámetros estadísticos
media_s    = mean(selenio);
mediana_s  = median(selenio);
moda_s     = mode(selenio);
var_pobl_s = var(selenio, 1); 
cuasivar_s = var(selenio);     

%muestreo de resultados por pantalla 
disp('=== PARÁMETROS ESTADÍSTICOS: SELENIO EN ALIMENTOS ===');
disp(['Media:                ', num2str(media_s)]);
disp(['Mediana:              ', num2str(mediana_s)]);
disp(['Moda:                 ', num2str(moda_s)]);
disp(['Varianza poblacional: ', num2str(var_pobl_s)]);
disp(['Cuasivarianza:        ', num2str(cuasivar_s)]);