%% Calibracao do extensometro, Ke (Q2)
% Adaptado de calculate_ke.m. Le o ensaio com o pente (data/input_strain.mat):
% a barra e deslocada por ranhuras sucessivas e a tensao do extensometro
% assenta em patamares. Para cada patamar calcula-se a tensao media e o
% angulo de deflexao da ponta; Ke e o declive da reta que passa pela origem
% e melhor ajusta os pontos (minimos quadrados).
% Grava as figuras em ../results/figuras_q2 (q2_ke_tempo, q2_ke_ajuste) e os resultados em results/calibra_ke.txt.

ficheiro = '../data/input_strain.mat';
L = 0.42;                       % comprimento da barra, medido [m]
passo = 0.25*2.54/100;          % ranhuras afastadas de 1/4 de polegada [m]
ranhuras = [0 1 2 3 4 5 6 7 0 -1 -2 -3 -4 -5 -6 -7 0]';   % sequencia do ensaio

S = load(ficheiro);
t = S.input.time(:);
v = S.input.signals.values(:);
Ts = median(diff(t));

%% Patamares: zonas onde o desvio padrao local e baixo
k = max(round(0.3/Ts), 3);
m1 = conv(v, ones(k,1)/k, 'same');
m2 = conv(v.^2, ones(k,1)/k, 'same');
dp_local = sqrt(max(m2 - m1.^2, 0));
limiar = max(3*median(dp_local), 0.005);

estavel = dp_local < limiar;
d = diff([0; estavel; 0]);
ini = find(d == 1);
fim = find(d == -1) - 1;

n_min = round(2/Ts);            % patamar com pelo menos 2 s
n_corte = round(0.5/Ts);        % descartar 0.5 s em cada ponta (transitorios)
ok = (fim - ini) >= n_min;
ini = ini(ok) + n_corte;
fim = fim(ok) - n_corte;
n = numel(ini);
if n ~= numel(ranhuras)
    error('Encontrados %d patamares, esperados %d. Verificar o sinal.', n, numel(ranhuras))
end

v_med = zeros(n, 1);
for i = 1:n
    v_med(i) = mean(v(ini(i):fim(i)));
end

%% Deflexao da ponta e ajuste
alfa = (ranhuras*passo/L)*180/pi;       % angulo [graus]
Ke = v_med \ alfa;                      % minimos quadrados, reta pela origem
res = alfa - Ke*v_med;                  % residuos [graus]
R2 = 1 - sum(res.^2)/sum((alfa - mean(alfa)).^2);
fprintf('Ke = %.4f graus/V\nErro maximo %.2f graus, rms %.2f graus, R2 = %.3f\n', ...
    Ke, max(abs(res)), sqrt(mean(res.^2)), R2)

if ~exist('../results', 'dir'), mkdir('../results'); end
fid = fopen('../results/calibra_ke.txt', 'w');
fprintf(fid, 'Calibracao do extensometro (data/input_strain.mat)\n');
fprintf(fid, 'L = %.2f m, passo = %.5f m, %d patamares\n', L, passo, n);
fprintf(fid, 'Ke = %.4f graus/V\n', Ke);
fprintf(fid, 'Erro maximo %.2f graus, rms %.2f graus, R2 = %.3f\n', max(abs(res)), sqrt(mean(res.^2)), R2);
fprintf(fid, '  ranhura   tensao [V]   angulo [graus]   residuo [graus]\n');
fprintf(fid, '  %5d     %8.3f     %8.2f        %8.2f\n', [ranhuras v_med alfa res]');
fclose(fid);

%% Figuras (aspeto por omissao do MATLAB, como figuras_q2.m)
% Duas figuras para subfiguras lado a lado no relatorio (0.59 e 0.39 da largura
% do texto, 6.27 in), letra Arial a 10 pt. Grava em ../results/figuras_q2
% (q2_ke_tempo e q2_ke_ajuste, PDF e PNG); requer a letra Arial.
ALT = 2.5; TAM = 10; LETRA = 'Arial';
cores = get(groot, 'DefaultAxesColorOrder');
azul = cores(1, :);
laranja = cores(2, :);
pasta = fullfile('..', 'results', 'figuras_q2');
if ~exist(pasta, 'dir'), mkdir(pasta); end

% Tensao no tempo, com os patamares usados e a ranhura de cada um por cima
[fig, ax] = figura_ke(0.59*6.27, ALT, LETRA, TAM);
h1 = plot(ax, t, v, '-', 'Color', azul, 'LineWidth', 0.75);
for i = 1:n
    h2 = plot(ax, t(ini(i):fim(i)), v(ini(i):fim(i)), '-', 'Color', laranja, 'LineWidth', 2);
    text(ax, mean(t([ini(i) fim(i)])), v_med(i) + 0.3, sprintf('%d', ranhuras(i)), ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
        'FontName', LETRA, 'FontSize', TAM - 1, 'Interpreter', 'none');
end
xlim(ax, [0 t(end)]); ylim(ax, [-2.5 2.5]);
xlabel(ax, 'Time [s]'); ylabel(ax, 'Voltage αₑ [V]');
legend(ax, [h1 h2], {'Strain gage', 'Plateaus used'}, 'Location', 'southwest', ...
    'FontName', LETRA, 'FontSize', TAM);
guardar_ke(fig, fullfile(pasta, 'q2_ke_tempo'));

% Medias dos patamares e reta de minimos quadrados pela origem
[fig, ax] = figura_ke(0.39*6.27, ALT, LETRA, TAM);
vv = [-2 2];
h1 = plot(ax, v_med, alfa, 'o', 'Color', azul, 'MarkerSize', 5);
h2 = plot(ax, vv, Ke*vv, '-', 'Color', laranja, 'LineWidth', 1.5);
xlim(ax, vv); ylim(ax, [-8 8]);
set(ax, 'XTick', -2:1:2, 'YTick', -8:4:8);
xlabel(ax, 'Mean voltage αₑ [V]'); ylabel(ax, 'Deflection α [°]');
legend(ax, [h1 h2], {'Plateaus', sprintf('Kₑ = %.2f °/V', Ke)}, 'Location', 'southeast', ...
    'FontName', LETRA, 'FontSize', TAM);
guardar_ke(fig, fullfile(pasta, 'q2_ke_ajuste'));

function [fig, ax] = figura_ke(larg, alt, letra, tam)
% Figura com o tamanho final e eixos por omissao do MATLAB (caixa, grelha
% cinzenta clara), so com letra e tamanho alterados
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [1 1 larg alt], ...
    'Color', 'w', 'UserData', [larg alt]);
tl = tiledlayout(fig, 1, 1, 'Padding', 'tight');
ax = nexttile(tl);
set(ax, 'FontName', letra, 'FontSize', tam, 'LabelFontSizeMultiplier', 1, ...
    'Box', 'on', 'XGrid', 'on', 'YGrid', 'on', 'TickLabelInterpreter', 'none');
hold(ax, 'on');
end

function guardar_ke(fig, nome)
dim = get(fig, 'UserData');
set(fig, 'Units', 'inches', 'Position', [1 1 dim]);
exportgraphics(fig, [nome '.pdf'], 'ContentType', 'vector', 'Padding', 'figure');
set(fig, 'Units', 'inches', 'Position', [1 1 dim]);
exportgraphics(fig, [nome '.png'], 'Resolution', 600, 'Padding', 'figure');
close(fig);
end
