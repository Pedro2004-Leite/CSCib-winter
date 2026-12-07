%% Figuras da Q2 (calibracao do potenciometro), para ficarem lado a lado no relatorio
% Recria as figuras pot_vs_motor e lsslope com o aspeto por omissao do MATLAB
% (cores da ColorOrder, grelha cinzenta clara, legenda com caixa, letra Arial),
% como as restantes figuras do relatorio, mas desenhadas ao tamanho final
% (cada uma com metade da largura do texto), para que os eixos e as legendas
% saiam legiveis quando inseridas a 0.49\linewidth.
% O ajuste de minimos quadrados segue Kp_Calc.m (rampa entre dois resets,
% sem os 2 pontos de cada extremo).
% Grava em ../results/figuras_q2 (PNG de 600 dpi e PDF vetorial).
% Requer a letra Arial instalada (no container: ~/.fonts e fc-cache -f).

S = load('../data/tensao_pot.mat');
t = S.tensao_pot.time(:);
v = S.tensao_pot.signals.values(:);

%% Estilo
LARG = 3.1;                       % largura [in]: 0.49 x 6.27 in (largura do texto, A4 com margens de 1 in)
ALT  = 2.5;                       % altura [in]
TAM  = 10;                        % texto [pt]: valores dos eixos, rotulos e legendas
LETRA = 'Arial';
cores = get(groot, 'DefaultAxesColorOrder');   % cores por omissao do MATLAB
azul = cores(1, :);
laranja = cores(2, :);
pasta = fullfile('..', 'results', 'figuras_q2');
if ~exist(pasta, 'dir'), mkdir(pasta); end

%% Resets e ajuste da primeira rampa completa (como em Kp_Calc.m)
dv = diff(v);
idx = find(dv < -1);
grupos = [1; find(diff(idx) > 1) + 1];
fins = [grupos(2:end) - 1; numel(idx)];
reset_idx = zeros(numel(grupos), 1);
for k = 1:numel(grupos)
    g = idx(grupos(k):fins(k));
    [~, j] = min(dv(g));
    reset_idx(k) = g(j) + 1;
end
i1 = reset_idx(1) + 2;
i2 = reset_idx(2) - 2;
tr = t(i1:i2);
vr = v(i1:i2);
p = polyfit(tr, vr, 1);
vfit = polyval(p, tr);
R2 = 1 - sum((vr - vfit).^2) / sum((vr - mean(vr)).^2);
fprintf('Rampa %.3f-%.3f s: declive %.4f V/s, R^2 = %.4f\n', tr(1), tr(end), p(1), R2);

%% Figura 1: tensao do potenciometro e entrada do motor
fig = nova_figura(LARG, ALT);
ax = eixos(fig, LETRA, TAM);
h1 = plot(ax, t, v, '-', 'Color', azul, 'LineWidth', 1);
h2 = plot(ax, t, ones(size(t)), '-', 'Color', laranja, 'LineWidth', 1);
xlim(ax, [50 60]); ylim(ax, [-6 9]);      % espaco no topo para a legenda
set(ax, 'XTick', 50:2:60, 'YTick', -6:2:6);
xlabel(ax, 'Time [s]'); ylabel(ax, 'Voltage [V]');
legenda(ax, [h1 h2], {'Potentiometer', 'Motor input'}, 'north', LETRA, TAM);
guardar(fig, LARG, ALT, fullfile(pasta, 'pot_vs_motor'));

%% Figura 2: ajuste de minimos quadrados de uma rampa
dec = 50;                         % um circulo a cada 50 amostras (0.05 s), como na original
fig = nova_figura(LARG, ALT);
ax = eixos(fig, LETRA, TAM);
h1 = plot(ax, tr(1:dec:end), vr(1:dec:end), 'o', 'Color', azul, 'MarkerSize', 4);
h2 = plot(ax, tr, vfit, '-', 'Color', laranja, 'LineWidth', 1.5);
xlim(ax, [50.25 54.6]); ylim(ax, [-6 6]);
set(ax, 'XTick', 51:1:54, 'YTick', -6:2:6);
xlabel(ax, 'Time [s]'); ylabel(ax, 'Voltage [V]');
legenda(ax, [h1 h2], {'Data', 'LS fit'}, 'southeast', LETRA, TAM);
text(ax, 50.45, 4.6, sprintf('R² = %.4f', R2), 'FontName', LETRA, 'FontSize', TAM, ...
    'Interpreter', 'none', 'BackgroundColor', 'w', 'EdgeColor', [0.15 0.15 0.15], 'Margin', 2);
guardar(fig, LARG, ALT, fullfile(pasta, 'lsslope'));

%% Funcoes auxiliares
function fig = nova_figura(larg, alt)
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [1 1 larg alt], ...
    'PaperUnits', 'inches', 'PaperSize', [larg alt], 'PaperPosition', [0 0 larg alt], ...
    'Color', 'w');
end

function ax = eixos(fig, letra, tam)
% Eixos com o aspeto por omissao do MATLAB (caixa, grelha cinzenta clara),
% so com a letra e o tamanho do texto alterados
tl = tiledlayout(fig, 1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
ax = nexttile(tl);
set(ax, 'FontName', letra, 'FontSize', tam, 'LabelFontSizeMultiplier', 1, ...
    'Box', 'on', 'XGrid', 'on', 'YGrid', 'on', 'TickLabelInterpreter', 'none');
hold(ax, 'on');
end

function legenda(ax, h, nomes, local, letra, tam)
% Legenda por omissao do MATLAB (caixa e fundo branco), dentro dos eixos
lg = legend(ax, h, nomes, 'Location', local, 'Orientation', ori(local), ...
    'FontName', letra, 'FontSize', tam);
try
    lg.ItemTokenSize = [14 18];   % amostra de linha mais curta (propriedade nao documentada)
catch
end
end

function o = ori(local)
% Legenda no topo numa linha; nos cantos em coluna
if strcmp(local, 'north'), o = 'horizontal'; else, o = 'vertical'; end
end

function guardar(fig, larg, alt, nome)
set(fig, 'Units', 'inches', 'Position', [1 1 larg alt]);
exportgraphics(fig, [nome '.pdf'], 'ContentType', 'vector', 'Padding', 'figure');
set(fig, 'Units', 'inches', 'Position', [1 1 larg alt]);
exportgraphics(fig, [nome '.png'], 'Resolution', 600, 'Padding', 'figure');
close(fig);
end
