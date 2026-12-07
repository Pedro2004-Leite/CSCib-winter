%% Figura da Q3: efeito da amplitude da onda quadrada (zona morta)
% Duas figuras para subfiguras lado a lado no relatorio, com o aspeto por
% omissao do MATLAB (como figuras_q2.m), letra Arial a 10 pt:
%   q3_amplitude_tempo  - variacao do angulo do eixo para cada amplitude
%   q3_amplitude_vel    - velocidade do eixo contra a amplitude e zona morta
% Grava em ../results/figuras_q3 (PDF e PNG); requer a letra Arial.
% Chamada por figuras_q3.m; tambem corre sozinha.

Kp = -32.99;                      % potenciometro [graus/V]
amps = [0.15 0.2 0.3 1 1.5];      % amplitudes ensaiadas [V]
ALT = 2.5; TAM = 10; LETRA = 'Arial';
cores = get(groot, 'DefaultAxesColorOrder');
pasta = fullfile('..', 'results', 'figuras_q3');
if ~exist(pasta, 'dir'), mkdir(pasta); end

%% Variacao do angulo do eixo no tempo (do maior para o menor, a ordem da legenda)
[fig, ax] = figura_amp(0.57*6.27, ALT, LETRA, TAM);
vel = zeros(size(amps));
h = gobjects(numel(amps), 1);
for k = numel(amps):-1:1
    S = load(sprintf('../data/exp2_quad_%gV.mat', amps(k)));
    t = S.dados.time;
    v = S.dados.signals.values;
    ang = (v(:,2) - v(1,2))*Kp;                 % variacao do angulo do eixo [graus]
    m = t <= 5;
    h(k) = plot(ax, t(m), ang(m), '-', 'Color', cores(numel(amps) + 1 - k, :), 'LineWidth', 1);
    j = find(t >= 0.5 & t <= 1.1);              % parte a velocidade constante
    p = polyfit(t(j), v(j,2), 1);
    vel(k) = p(1)*Kp;                           % velocidade do eixo [graus/s]
end
xlim(ax, [0 5]); ylim(ax, [-20 170]);
set(ax, 'XTick', 0:1:5, 'YTick', 0:50:150);
xlabel(ax, 'Time [s]'); ylabel(ax, 'Shaft angle change [°]');
nomes = arrayfun(@(a) sprintf('±%g V', a), amps, 'UniformOutput', false);
legend(ax, flip(h), flip(nomes), 'Location', 'eastoutside', 'FontName', LETRA, 'FontSize', TAM);
guardar_amp(fig, fullfile(pasta, 'q3_amplitude_tempo'));

%% Velocidade do eixo contra a amplitude
pf = polyfit(amps(3:end), vel(3:end), 1);       % reta pelos pontos fora da zona morta
a0 = -pf(2)/pf(1);                              % amplitude onde a velocidade se anula
xx = [0 1.6];
[fig, ax] = figura_amp(0.41*6.27, ALT, LETRA, TAM);
hr = plot(ax, xx, polyval(pf, xx), '-', 'Color', cores(2, :), 'LineWidth', 1);
hp = plot(ax, amps, vel, 'o', 'Color', cores(1, :), 'MarkerSize', 5, 'LineWidth', 1);
hz = plot(ax, a0, 0, 's', 'Color', cores(4, :), 'MarkerFaceColor', cores(4, :), 'MarkerSize', 6);
xlim(ax, xx); ylim(ax, [-30 140]);
set(ax, 'XTick', 0:0.5:1.5, 'YTick', 0:50:100);
xlabel(ax, 'Square-wave amplitude [V]'); ylabel(ax, 'Shaft speed [°/s]');
legend(ax, [hp hr hz], {'Measured', 'Linear fit', 'Dead zone'}, ...
    'Location', 'northwest', 'FontName', LETRA, 'FontSize', TAM);
guardar_amp(fig, fullfile(pasta, 'q3_amplitude_vel'));
fprintf('Zona morta: %.2f V; ganho fora da zona morta: %.0f graus/s por V\n', a0, pf(1))

function [fig, ax] = figura_amp(larg, alt, letra, tam)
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

function guardar_amp(fig, nome)
dim = get(fig, 'UserData');
set(fig, 'Units', 'inches', 'Position', [1 1 dim]);
exportgraphics(fig, [nome '.pdf'], 'ContentType', 'vector', 'Padding', 'figure');
set(fig, 'Units', 'inches', 'Position', [1 1 dim]);
exportgraphics(fig, [nome '.png'], 'Resolution', 600, 'Padding', 'figure');
close(fig);
end
