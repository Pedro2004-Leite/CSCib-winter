%% Figura do relatorio (4.7): resposta no tempo com accao integral (LQI)
% Mesmo estilo da figura do pre-filtro (figura_q4_prefiltro.m), em duas
% subfiguras lado a lado. Ensaios da planta com R = 110, Rv = 0.1, Qw = 100 I
% e referencia quadrada de +-20 graus a 0.2 Hz, com peso do erro integrado
% qi = 0.005 (a) e 0.05 (b).
% Dados: ../data/lqi. Grava PNG a 600 dpi em ../results/figuras_q4_simples.
% Correr a partir da pasta matlab.

pasta = fullfile('..', 'results', 'figuras_q4_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
AZUL = [0 0.4470 0.7410];
LT = 6.27;                       % largura do texto [in]
qis = {'qi0p005', 'qi0p05'};
nomes = {'q4_integrador_a', 'q4_integrador_b'};
tMax = 16;                       % janela mostrada [s]

for k = 1:2
    S = load(fullfile('..', 'data', 'lqi', ['lqi_R110_Rv0p1_Qw100_' qis{k} '.mat']));
    res = S.res;
    i = res.t <= tMax;
    fig = nova_figura_classica(0.49*LT, 1.5);
    hold on
    plot(res.t(i), res.r(i), '--', 'Color', 'k', 'LineWidth', 0.5)
    plot(res.t(i), res.yraw(i), '-', 'Color', AZUL, 'LineWidth', 0.5)
    xlim([0 tMax]), ylim([-30 50]), xticks(0:2:14), yticks(-30:10:30)
    xlabel('Time [s]'), ylabel('Tip angle [\circ]')
    legend({'r', 'y'}, 'Location', 'north', 'NumColumns', 2)
    guarda_figura_classica(fig, fullfile(pasta, nomes{k}))
end
