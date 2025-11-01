% --- 1. Cargar la estructura 'bers0' existente ---
disp('Cargando la estructura base desde bers0.mat...');
load('bers0.mat'); 
% Ahora tienes la variable 'bers0' en tu Workspace.


% =================================================================
% PASO 1: CORRER LA SIMULACIÓN PARA VARIOS PUNTOS
% =================================================================

% Define el rango de Eb/N0 que quieres simular (ej. 0 a 10 dB)
EbNo_dB = 0:1:10; 

% Prepara vectores para guardar TODOS los resultados
ber_results = zeros(size(EbNo_dB));
num_bits_processed = zeros(size(EbNo_dB));

% Bucle para correr la simulación para cada valor de Eb/N0
for i = 1:length(EbNo_dB)
    % Asigna el valor de Eb/N0 actual a una variable
    % IMPORTANTE: El bloque AWGN Channel en Simulink debe tener 
    % su parámetro Eb/No (dB) puesto como 'current_EbNo' para que esto funcione.
    current_EbNo = EbNo_dB(i); 
    
    % Corre tu modelo de Simulink (REEMPLAZA el nombre si es diferente)
    sim('QPSK_RedesOpticas.slx'); 
    
    % Guarda los resultados desde el vector 'ErrorVec'
    % ErrorVec = [BER, Símbolos_Comparados, Símbolos_Erróneos]
    ber_results(i) = ErrorVec(1);
    
    % Para QPSK, cada símbolo son 2 bits.
    num_bits_processed(i) = ErrorVec(2) * 2; 
    
    % Muestra el progreso en la ventana de comandos
    fprintf('Simulación para Eb/N0 = %d dB completada. BER = %e\n', current_EbNo, ber_results(i));
end

disp('¡Todas las simulaciones han terminado!');

% =================================================================
% PASO 2: CREAR LA ESTRUCTURA EXACTA QUE BERTOOL ESPERA
% =================================================================

% --- 3. Reemplazar los datos en la estructura 'bers0' ---
disp('Actualizando la estructura bers0 con los nuevos resultados...');

% --- Actualización de datos numéricos (para graficar) ---
bers0.data{1, 1} = EbNo_dB;
bers0.data{1, 2} = ber_results;
bers0.paramsEvaled.EbNo = EbNo_dB;

% --- Actualización de 'params' (configuración) ---
ebno_step = EbNo_dB(2) - EbNo_dB(1);
ebno_str = sprintf('%d:%d:%d', EbNo_dB(1), ebno_step, EbNo_dB(end));
bers0.params.EbNo = ebno_str;

% --- ¡NUEVO! Actualización de 'dataView' (para la GUI) ---
disp('Actualizando dataView para la GUI de bertool...');

% Convertir los vectores numéricos a strings separados por comas
ebno_str_display = sprintf('%g, ', EbNo_dB);
ebno_str_display = ebno_str_display(1:end-2); % Quita la última coma y espacio

ber_str_display = sprintf('%.4e, ', ber_results); % Usamos notación científica
ber_str_display = ber_str_display(1:end-2); % Quita la última coma y espacio

% Asignar a dataView (casillas 2, 3 y 4)
bers0.dataView{1, 2} = 'Mi Sim QPSK (Simulink)'; % <-- ¡Tu nombre de simulación!
bers0.dataView{1, 3} = ebno_str_display;        % Vector EbNo como string
bers0.dataView{1, 4} = ber_str_display;         % Vector BER como string
% --------------------------------------------------------

% --- 4. Guardar la estructura modificada en un NUEVO archivo ---
save('mis_resultados_actualizados.mat', 'bers0');

fprintf('¡Estructura actualizada y guardada en "mis_resultados_actualizados.mat"!\n');
fprintf('Puedes cargar este nuevo archivo directamente en bertool.\n');