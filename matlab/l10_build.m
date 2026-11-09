%% L10 - Constroi o diagrama Simulink do LQG em tempo real (Figura 11 dos apontamentos)
% Gera ../simulink/L10/l10_rt.slx: controlador (observador corrente + K + pre-filtro)
% e o subsistema "Plant" com os blocos de I/O do Simulink Desktop Real-Time
% (D/A + 2 A/D + Kp/Ke + passa-baixo), com a configuracao do L3 (PCI-6221, canais 1 =
% potenciometro e 2 = extensometro, D/A canal 1).
% Os parametros nao ficam no modelo: os blocos usam variaveis do workspace
% (A B C M K Nbar Ts af Kp Ke ...), que o l10_run.m coloca la.

clear; close all
pasta = fullfile(fileparts(mfilename('fullpath')), '..', 'simulink', 'L10');
if ~exist(pasta, 'dir'), mkdir(pasta); end
pasta = char(java.io.File(pasta).getCanonicalPath());

construir('l10_rt', pasta);
fprintf('Modelo gravado em %s\n', pasta)

%% ------------------------------------------------------------------------
function construir(mdl, pasta)
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl); load_system(mdl);
set_param(mdl, 'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
    'FixedStep', 'Ts', 'StopTime', 'T_stop', 'SaveTime', 'off', 'SaveOutput', 'off');
% R2026a: alvo do Simulink Desktop Real-Time (sldrt.tlc); o modelo corre em modo Normal,
% sincronizado com o relogio de tempo real pelo kernel, sem build nem modo External.
set_param(mdl, 'SystemTargetFile', 'sldrt.tlc');

% Fonte da referencia: gerador de sinais (onda quadrada) como no L2/L3
add_block('simulink/Sources/Signal Generator', [mdl '/Reference'], ...
    'WaveForm', 'square', 'Amplitude', 'r_amp', 'Frequency', 'r_freq', 'Units', 'Hertz', ...
    'Position', [40 100 100 140]);

% Controlador (Figura 11): entradas r e y, saidas u e xh
controlador(mdl);
set_param([mdl '/LQG'], 'Position', [220 90 340 170]);

planta_real(mdl);
set_param([mdl '/Plant'], 'Position', [440 90 560 190]);

% Registo: mesmo formato dos ensaios anteriores, colunas [u thetae alphae r y xh]
% (as tres primeiras sao as que o l10_run.m le; xh tem 5 estados)
add_block('simulink/Signal Routing/Mux', [mdl '/Mux'], 'Inputs', '[1 1 1 1 1 5]', ...
    'Position', [640 60 645 260]);
add_block('simulink/Sinks/To Workspace', [mdl '/dados'], 'VariableName', 'dados', ...
    'SaveFormat', 'Structure With Time', 'SampleTime', 'Ts', 'Position', [700 150 780 180]);
add_line(mdl, 'Mux/1', 'dados/1');

% Scope: referencia, saida e comando
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'NumInputPorts', '3', 'Position', [720 280 760 360]);

% Ligacoes
add_line(mdl, 'Reference/1', 'LQG/1', 'autorouting', 'smart');
add_line(mdl, 'LQG/1', 'Plant/1', 'autorouting', 'smart');
add_line(mdl, 'Plant/1', 'LQG/2', 'autorouting', 'smart');
add_line(mdl, 'LQG/1', 'Mux/1', 'autorouting', 'smart');
add_line(mdl, 'Plant/2', 'Mux/2', 'autorouting', 'smart');
add_line(mdl, 'Plant/3', 'Mux/3', 'autorouting', 'smart');
add_line(mdl, 'Reference/1', 'Mux/4', 'autorouting', 'smart');
add_line(mdl, 'Plant/1', 'Mux/5', 'autorouting', 'smart');
add_line(mdl, 'LQG/2', 'Mux/6', 'autorouting', 'smart');
add_line(mdl, 'Reference/1', 'Scope/1', 'autorouting', 'smart');
add_line(mdl, 'Plant/1', 'Scope/2', 'autorouting', 'smart');
add_line(mdl, 'LQG/1', 'Scope/3', 'autorouting', 'smart');

% Nomes de todos os blocos visiveis nas figuras (para a checklist)
for sistema = {mdl, [mdl '/LQG'], [mdl '/Plant']}
    for b = find_system(sistema{1}, 'SearchDepth', 1, 'Type', 'Block')'
        set_param(b{1}, 'ShowName', 'on');
    end
end

set_param(mdl, 'Description', ['Tempo real (Simulink Desktop Real-Time). ' ...
    'Correr com l10_run.m (R2026a, alvo sldrt.tlc, modo Normal).']);
save_system(mdl, fullfile(pasta, [mdl '.slx']));
close_system(mdl);
end

%% ------------------------------------------------------------------------
function controlador(mdl)
% Observador corrente (Figura 6/11):  xp = A xh + B u(k-1);  xh = xp + M (y - C xp)
% Lei de controlo:  u = Nbar r - K xh
s = [mdl '/LQG'];
add_block('simulink/Ports & Subsystems/Subsystem', s);
delete_line(s, 'In1/1', 'Out1/1'); delete_block([s '/In1']); delete_block([s '/Out1']);

add_block('simulink/Sources/In1', [s '/r'], 'Port', '1', 'Position', [20 53 50 67]);
add_block('simulink/Sources/In1', [s '/y'], 'Port', '2', 'Position', [20 273 50 287]);
add_block('simulink/Sinks/Out1', [s '/u'], 'Port', '1', 'Position', [560 53 590 67]);
add_block('simulink/Sinks/Out1', [s '/xh'], 'Port', '2', 'Position', [560 313 590 327]);

add_block('simulink/Math Operations/Gain', [s '/Nbar'], 'Gain', 'Nbar', ...
    'Position', [100 45 150 75], 'BackgroundColor', 'cyan');
add_block('simulink/Math Operations/Sum', [s '/Sum1'], 'Inputs', '+-', ...
    'IconShape', 'round', 'Position', [200 50 220 70]);

% Predicao: xp(k+1) = A xh(k) + B u(k)
add_block('simulink/Math Operations/Gain', [s '/B'], 'Gain', 'B', ...
    'Multiplication', 'Matrix(K*u)', 'Position', [380 110 430 140], 'BackgroundColor', 'green');
add_block('simulink/Math Operations/Sum', [s '/Sum2'], 'Inputs', '++', ...
    'IconShape', 'round', 'Position', [470 115 490 135]);
add_block('simulink/Discrete/Unit Delay', [s '/z'], 'InitialCondition', 'zeros(size(A,1),1)', ...
    'SampleTime', 'Ts', 'Position', [520 110 560 140], 'BackgroundColor', 'green');
add_block('simulink/Math Operations/Gain', [s '/A'], 'Gain', 'A', ...
    'Multiplication', 'Matrix(K*u)', 'Position', [380 190 430 220], 'Orientation', 'left', ...
    'BackgroundColor', 'green');

% Correccao: xh = xp + M (y - C xp)
add_block('simulink/Math Operations/Gain', [s '/C'], 'Gain', 'C', ...
    'Multiplication', 'Matrix(K*u)', 'Position', [520 190 570 220], 'BackgroundColor', 'green');
add_block('simulink/Math Operations/Sum', [s '/Sum3'], 'Inputs', '+-', ...
    'IconShape', 'round', 'Position', [620 265 640 285]);
add_block('simulink/Math Operations/Gain', [s '/M'], 'Gain', 'M', ...
    'Multiplication', 'Matrix(K*u)', 'Position', [680 262 730 292], 'BackgroundColor', 'green');
add_block('simulink/Math Operations/Sum', [s '/Sum4'], 'Inputs', '++', ...
    'IconShape', 'round', 'Position', [780 305 800 325]);

% Realimentacao de estado
add_block('simulink/Math Operations/Gain', [s '/K'], 'Gain', 'K', ...
    'Multiplication', 'Matrix(K*u)', 'Position', [380 320 430 350], 'Orientation', 'left', ...
    'BackgroundColor', 'magenta');

L = @(a, b) add_line(s, a, b, 'autorouting', 'smart');
L('r/1', 'Nbar/1'); L('Nbar/1', 'Sum1/1'); L('Sum1/1', 'u/1'); L('Sum1/1', 'B/1');
L('B/1', 'Sum2/1'); L('A/1', 'Sum2/2'); L('Sum2/1', 'z/1');
L('z/1', 'C/1'); L('z/1', 'Sum4/1');
L('y/1', 'Sum3/1'); L('C/1', 'Sum3/2'); L('Sum3/1', 'M/1'); L('M/1', 'Sum4/2');
L('Sum4/1', 'A/1'); L('Sum4/1', 'K/1'); L('Sum4/1', 'xh/1'); L('K/1', 'Sum1/2');
end

%% ------------------------------------------------------------------------
function planta_real(mdl)
% Fronteira da planta = a do modelo identificado: u [V] -> y. O modelo (final.mat) e o
% ARMAX de identificacao.m (saida diferenciada e filtrada) mais o integrador do motor
% (converte_ss.m); logo y e o angulo da ponta da barra filtrado por um passa-baixo
%   (1-af)/(1-af z^-1)   e com zero no instante inicial (os dados foram retirados de tendencia).
s = [mdl '/Plant'];
add_block('simulink/Ports & Subsystems/Subsystem', s);
delete_line(s, 'In1/1', 'Out1/1'); delete_block([s '/In1']); delete_block([s '/Out1']);
add_block('simulink/Sources/In1', [s '/u'], 'Port', '1', 'Position', [20 53 50 67]);
add_block('simulink/Sinks/Out1', [s '/y'], 'Port', '1', 'Position', [900 53 930 67]);
add_block('simulink/Sinks/Out1', [s '/thetae'], 'Port', '2', 'Position', [900 123 930 137]);
add_block('simulink/Sinks/Out1', [s '/alphae'], 'Port', '3', 'Position', [900 183 930 197]);

% Blocos de I/O do Simulink Desktop Real-Time (configuracao do L3)
ao = add_block('sldrtlib/Analog Output', [s '/DA motor'], 'Position', [120 40 200 80]);
ai1 = add_block('sldrtlib/Analog Input', [s '/AD potentiometer'], 'Position', [120 110 200 150]);
ai2 = add_block('sldrtlib/Analog Input', [s '/AD strain gauge'], 'Position', [120 170 200 210]);
cfg = {'SampleTime', 'Ts', 'DrvName', 'National_Instruments/PCI-6221', 'RangeMode', '1', ...
    'VoltRange', '1'};
set_param(ao, cfg{:}, 'Channels', '1', 'InitialValue', '0', 'FinalValue', '0');
set_param(ai1, cfg{:}, 'Channels', '1');
set_param(ai2, cfg{:}, 'Channels', '2');

% Sensores -> angulo da ponta: y = Kp*thetae + Ke*alphae [graus]
add_block('simulink/Math Operations/Gain', [s '/Kp'], 'Gain', 'Kp', 'Position', [250 115 300 145]);
add_block('simulink/Math Operations/Gain', [s '/Ke'], 'Gain', 'Ke', 'Position', [250 175 300 205]);
add_block('simulink/Math Operations/Sum', [s '/Sum'], 'Inputs', '++', ...
    'IconShape', 'round', 'Position', [350 150 370 170]);

% Zero inicial: y0 = primeira amostra de y_bruto, retida (y_bruto - y0 = 0 no arranque)
add_block('simulink/Discrete/Unit Delay', [s '/y0'], 'SampleTime', 'Ts', 'InitialCondition', '0', ...
    'Position', [420 220 460 250]);
add_block('simulink/Sources/Constant', [s '/one'], 'Value', '1', 'SampleTime', 'Ts', ...
    'Position', [420 280 450 300]);
add_block('simulink/Discrete/Unit Delay', [s '/first'], 'SampleTime', 'Ts', ...
    'InitialCondition', '0', 'Position', [480 275 520 305]);
add_block('simulink/Signal Routing/Switch', [s '/Sw'], 'Criteria', 'u2 >= Threshold', ...
    'Threshold', '0.5', 'Position', [560 220 600 290]);
add_block('simulink/Math Operations/Sum', [s '/Diff'], 'Inputs', '+-', ...
    'IconShape', 'round', 'ShowName', 'off', 'Position', [650 150 670 170]);
add_block('simulink/Discrete/Discrete Transfer Fcn', [s '/Low-pass'], ...
    'Numerator', '(1-af)*[1 0]', 'Denominator', '[1 -af]', 'SampleTime', 'Ts', ...
    'Position', [720 140 800 180], 'BackgroundColor', 'yellow');


L = @(a, b) add_line(s, a, b, 'autorouting', 'smart');
L('u/1', 'DA motor/1');
L('AD potentiometer/1', 'Kp/1'); L('AD strain gauge/1', 'Ke/1');
L('Kp/1', 'Sum/1'); L('Ke/1', 'Sum/2');
L('Sum/1', 'Sw/3'); L('Sw/1', 'y0/1'); L('y0/1', 'Sw/1');
L('one/1', 'first/1'); L('first/1', 'Sw/2');
L('Sum/1', 'Diff/1'); L('Sw/1', 'Diff/2'); L('Diff/1', 'Low-pass/1'); L('Low-pass/1', 'y/1');
L('AD potentiometer/1', 'thetae/1'); L('AD strain gauge/1', 'alphae/1');
end
