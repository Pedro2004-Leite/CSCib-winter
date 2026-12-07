%% Figuras 1 e 3 do relatorio (Q2) com a formatacao basica do MATLAB
% Mesmo estilo da figura do polo do filtro (Fig. 5): cores por omissao,
% linhas finas, marcadores pequenos, grelha, caixa, legenda simples e Arial.
% As figuras sao desenhadas ao tamanho final, para o texto sair com o mesmo
% tamanho (9.5 pt) quando inseridas no relatorio.
% Dados: ../data/tensao_pot.mat e ../data/input_strain.mat.
% Grava PNG a 600 dpi em ../results/figuras_q2_simples (no PDF vetorial os
% indices e letras gregas das legendas saem mal desenhados).
% Correr a partir da pasta matlab.

pasta = fullfile('..', 'results', 'figuras_q2_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end

LT = 6.27;          % largura do texto [in]
ALT = 2.35;         % altura de todas as figuras [in]
AZUL = [0 0.4470 0.7410];   % cores classicas, as da Fig. 5
AMARELO = [0.9290 0.6940 0.1250];
LARANJA = [0.8500 0.3250 0.0980];   % retas ajustadas (Figs. 1b e 3b)

%% Dados do potenciometro
S = load('../data/tensao_pot.mat');
t = S.tensao_pot.time(:);
v = S.tensao_pot.signals.values(:);

% Primeira rampa completa entre dois resets (como em Kp_Calc.m)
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
rampa = reset_idx(1)+2 : reset_idx(2)-2;
tr = t(rampa);
vr = v(rampa);
p = polyfit(tr, vr, 1);
vfit = polyval(p, tr);
R2 = 1 - sum((vr - vfit).^2) / sum((vr - mean(vr)).^2);
fprintf('Potenciometro: declive %.4f V/s, R^2 = %.4f\n', p(1), R2);

%% Figura 1a
fig = nova_figura_classica(0.49*LT, ALT);
plot(t, v, 'Color', AZUL, 'LineWidth', 0.5)
hold on
plot(t, ones(size(t)), 'Color', AMARELO, 'LineWidth', 0.5)
xlim([50 60]), ylim([-6 11]), yticks(-6:3:9)
xlabel('Time [s]'), ylabel('\theta_e [V]')
legend('Potentiometer', 'Motor input', 'Location', 'northeast')
guarda_figura_classica(fig, fullfile(pasta, 'pot_vs_motor'))

%% Figura 1b
fig = nova_figura_classica(0.49*LT, ALT);
amostra = 1:100:numel(tr);
plot(tr(amostra), vr(amostra), 'o', 'Color', AZUL, 'MarkerSize', 2.8, 'LineWidth', 0.5)
hold on
plot(tr, vfit, 'Color', LARANJA, 'LineWidth', 0.5)
xlim([50 55]), ylim([-6 6]), yticks(-6:2:6)
xlabel('Time [s]'), ylabel('\theta_e [V]')
legend('Data', 'LS fit', 'Location', 'southeast')
guarda_figura_classica(fig, fullfile(pasta, 'lsslope'))

%% Dados do extensometro (mesmo metodo de calibra_ke.m)
S = load('../data/input_strain.mat');
t = S.input.time(:);
v = S.input.signals.values(:);
Ts = median(diff(t));
L = 0.42;                       % comprimento da barra [m]
passo = 0.25*2.54/100;          % distancia entre ranhuras [m]
ranhuras = [0 1 2 3 4 5 6 7 0 -1 -2 -3 -4 -5 -6 -7 0]';

k = max(round(0.3/Ts), 3);
m1 = conv(v, ones(k,1)/k, 'same');
m2 = conv(v.^2, ones(k,1)/k, 'same');
dp = sqrt(max(m2 - m1.^2, 0));
estavel = dp < max(3*median(dp), 0.005);
d = diff([0; estavel; 0]);
ini = find(d == 1);
fim = find(d == -1) - 1;
longo = (fim - ini) >= round(2/Ts);
ini = ini(longo) + round(0.5/Ts);
fim = fim(longo) - round(0.5/Ts);
n = numel(ini);
assert(n == numel(ranhuras), 'Encontrados %d patamares, esperados %d.', n, numel(ranhuras))

v_med = arrayfun(@(a, b) mean(v(a:b)), ini, fim);
alfa = ranhuras*passo/L*180/pi;
Ke = v_med \ alfa;
res = alfa - Ke*v_med;
fprintf('Extensometro: Ke = %.4f graus/V, rms %.2f, max %.2f, R^2 = %.3f\n', ...
    Ke, sqrt(mean(res.^2)), max(abs(res)), 1 - sum(res.^2)/sum((alfa - mean(alfa)).^2));

%% Figura 3a
fig = nova_figura_classica(0.59*LT, ALT);
h1 = plot(t, v, 'Color', AZUL, 'LineWidth', 0.5);
hold on
for i = 1:n
    h2 = plot(t(ini(i):fim(i)), v(ini(i):fim(i)), 'Color', AMARELO, 'LineWidth', 1.2);
    text(mean(t([ini(i) fim(i)])), v_med(i) + 0.22, sprintf('%d', ranhuras(i)), ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 8)
end
xlim([0 t(end)]), ylim([-2.5 2.5])
xlabel('Time [s]'), ylabel('Voltage \alpha_e [V]')
legend([h1 h2], 'Strain gage', 'Plateaus used', 'Location', 'southwest')
guarda_figura_classica(fig, fullfile(pasta, 'q2_ke_tempo'))

%% Figura 3b
fig = nova_figura_classica(0.39*LT, ALT);
plot(v_med, alfa, 'o', 'Color', AZUL, 'MarkerSize', 2.8, 'LineWidth', 0.5)
hold on
plot([-2 2], Ke*[-2 2], 'Color', LARANJA, 'LineWidth', 0.5)
xlim([-2 2]), ylim([-8 8]), xticks(-2:1:2), yticks(-8:4:8)
xlabel('Mean voltage \alpha_e [V]'), ylabel('Deflection \alpha [\circ]')
legend('Plateaus', sprintf('K_e = %.2f \\circ/V', Ke), 'Location', 'southeast')
guarda_figura_classica(fig, fullfile(pasta, 'q2_ke_ajuste'))
