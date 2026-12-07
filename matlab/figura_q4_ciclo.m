%% Figura do relatorio (4.2): malha fechada completa usada nos ensaios
% Diagrama de apresentacao, no mesmo estilo da figura 2. Reflete o que foi
% registado nos ensaios do L12: y = Kp*thetae + Ke*alphae, passa-baixo com
% af = 0.8, u = Nbar*r - K*xh, sem compensacao da zona morta.
% Grava SVG em ../results/figuras_q4_simples; converter no anfitriao com
% rsvg-convert -f pdf -o q4_ciclo.pdf q4_ciclo.svg. Correr em matlab/.

pasta = fullfile(pwd, '..', 'results', 'figuras_q4_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
m = 'fig_ciclo';
if bdIsLoaded(m), close_system(m, 0); end
new_system(m); load_system(m);

add_block('simulink/Sources/Signal Generator', [m '/Reference'], 'Position', [30 40 80 80]);
bloco(m, 'LQG', [170 40 280 120], 2, 1, ...
    'disp(''LQG\ncontroller''); port_label(''input'',1,''r''); port_label(''input'',2,''y''); port_label(''output'',1,''u'')');
bloco(m, 'DA', [340 65 390 95], 1, 1, 'disp(''D/A'')');
bloco(m, 'Plant', [455 40 575 120], 1, 2, ['disp(''Motor +\nflexible bar''); ' ...
     'port_label(''output'',1,[char(952) ''e'']); port_label(''output'',2,[char(945) ''e''])']);
bloco(m, 'AD strain', [465 165 515 195], 1, 1, 'disp(''A/D'')');
bloco(m, 'AD pot', [465 225 515 255], 1, 1, 'disp(''A/D'')');
set_param([m '/AD strain'], 'Orientation', 'left')
set_param([m '/AD pot'], 'Orientation', 'left')
add_block('simulink/Math Operations/Gain', [m '/Ke'], 'Gain', 'Ke', ...
    'Orientation', 'left', 'Position', [390 163 430 197]);
add_block('simulink/Math Operations/Gain', [m '/Kp'], 'Gain', 'Kp', ...
    'Orientation', 'left', 'Position', [390 223 430 257]);
add_block('simulink/Math Operations/Sum', [m '/Sum'], 'Inputs', '++|', ...
    'IconShape', 'rectangular', 'Orientation', 'left', 'Position', [320 190 340 230]);
add_block('simulink/Discrete/Discrete Transfer Fcn', [m '/Low-pass filter'], ...
    'Numerator', '[0.2 0]', 'Denominator', '[1 -0.8]', 'SampleTime', '0.02', ...
    'Orientation', 'left', 'Position', [190 186 270 234]);
set_param([m '/Sum'], 'Inputs', '++')

nomes = {'Reference', 'Low-pass filter'};
todos = find_system(m, 'SearchDepth', 1, 'Type', 'Block');
for i = 1:numel(todos)
    nome = get_param(todos{i}, 'Name');
    set_param(todos{i}, 'FontName', 'Arial', 'FontSize', '12', 'DropShadow', 'off', ...
        'HideAutomaticName', 'off', 'ShowName', 'off')
    if any(strcmp(nome, nomes)), set_param(todos{i}, 'ShowName', 'on'), end
end

in  = @(b, k) posicao([m '/' b], 'Inport', k);
out = @(b, k) posicao([m '/' b], 'Outport', k);
liga(m, out('Reference',1), [], in('LQG',1), '');
liga(m, out('LQG',1), [], in('DA',1), '');
liga(m, out('DA',1), [], in('Plant',1), '');
a = out('Plant',1);  b = in('AD pot',1);
liga(m, a, [625 a(2); 625 b(2)], b, '');
a = out('Plant',2);  b = in('AD strain',1);
liga(m, a, [600 a(2); 600 b(2)], b, '');
liga(m, out('AD strain',1), [], in('Ke',1), '');
liga(m, out('AD pot',1), [], in('Kp',1), '');
a = out('Ke',1);  b = in('Sum',1);
liga(m, a, [365 a(2); 365 b(2)], b, '');
a = out('Kp',1);  b = in('Sum',2);
liga(m, a, [365 a(2); 365 b(2)], b, '');
a = out('Sum',1);  b = in('Low-pass filter',1);
liga(m, a, [], b, '');
a = out('Low-pass filter',1);  b = in('LQG',2);
liga(m, a, [135 a(2); 135 b(2)], b, '');

print(['-s' m], '-dsvg', fullfile(pasta, 'q4_ciclo.svg'));
close_system(m, 0);

function bloco(m, nome, pos, ne, ns, desenho)
% Subsistema com mascara, so para apresentacao
s = [m '/' nome];
add_block('simulink/Ports & Subsystems/Subsystem', s, 'Position', pos);
delete_line(s, 'In1/1', 'Out1/1'); delete_block([s '/In1']); delete_block([s '/Out1']);
for k = 1:ne, add_block('simulink/Sources/In1', sprintf('%s/e%d', s, k)); end
for k = 1:ns, add_block('simulink/Sinks/Out1', sprintf('%s/s%d', s, k)); end
set_param(s, 'Mask', 'on', 'MaskDisplay', desenho, 'MaskIconOpaque', 'opaque')
end

function p = posicao(b, tipo, k)
h = get_param(b, 'PortHandles');
p = get_param(h.(tipo)(k), 'Position');
end

function liga(m, a, meio, b, nome)
if isempty(meio) && abs(a(2) - b(2)) > 1
    xm = (a(1) + b(1))/2; meio = [xm a(2); xm b(2)];
end
h = add_line(m, [a; meio; b]);
if ~isempty(nome), set_param(h, 'Name', nome, 'FontName', 'Arial', 'FontSize', 12), end
end
