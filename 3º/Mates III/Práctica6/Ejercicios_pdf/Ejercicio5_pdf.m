med_A = [105, 124, 126, 134, 120, 119, 133, 142, 145, 170, 123, 108, 112, 132, 136, 156, 200];
med_R = [221, 227, 280, 261, 264, 238, 236, 240, 250, 230, 236, 240, 253, 273, 516, 256, 271];

%callculo de parámetros para Amantadina 
media_A    = mean(med_A);
mediana_A  = median(med_A);
moda_A     = mode(med_A);
var_pobl_A = var(med_A, 1);  
cuasivar_A = var(med_A);     
std_pobl_A = std(med_A, 1);  

%calculo de parámetros para Rimantadina
media_R    = mean(med_R);
mediana_R  = median(med_R);
moda_R     = mode(med_R);
var_pobl_R = var(med_R, 1);  
cuasivar_R = var(med_R);     
std_pobl_R = std(med_R, 1);  

%resultados por consola sin usar %e
disp('=== PARÁMETROS ESTADÍSTICOS: AMANTADINA (A) ===');
disp(['Media:                     ', num2str(media_A)]);
disp(['Mediana:                   ', num2str(mediana_A)]);
disp(['Moda:                      ', num2str(moda_A)]);
disp(['Varianza poblacional:      ', num2str(var_pobl_A)]);
disp(['Cuasivarianza:             ', num2str(cuasivar_A)]);
disp(['Desviación típica:         ', num2str(std_pobl_A)]);
disp(' ');

disp('=== PARÁMETROS ESTADÍSTICOS: RIMANTADINA (R) ===');
disp(['Media:                     ', num2str(media_R)]);
disp(['Mediana:                   ', num2str(mediana_R)]);
disp(['Moda:                      ', num2str(moda_R)]);
disp(['Varianza poblacional:      ', num2str(var_pobl_R)]);
disp(['Cuasivarianza:             ', num2str(cuasivar_R)]);
disp(['Desviación típica:         ', num2str(std_pobl_R)]);