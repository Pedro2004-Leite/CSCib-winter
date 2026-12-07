%% Figura do relatorio (4.6): resposta da planta com e sem pre-filtro
% Mesmo estilo das outras figuras (ver nova_figura_classica.m), com o azul
% classico do MATLAB. Ensaios do L11 (R = 110, Rv = 0.01, Qw = 100 I):
% com pre-filtro (r = +-20 graus) e sem (Nbar = 1, r = +-2 graus).
% Dados: ../data/l11. Grava PNG a 600 dpi em ../results/figuras_q4_simples.
% Correr a partir da pasta matlab.

pasta = fullfile('..', 'results', 'figuras_q4_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
AZUL = [0 0.4470 0.7410];
LT = 6.27;                       % largura do texto [in]
ficheiros = {'l10_R110_Rv0p01_Qw100.mat', 'l10_R110_Rv0p01_Qw100_sempf.mat'};
nomes = {'q4_prefiltro_com', 'q4_prefiltro_sem'};
tMax = 16;                       % janela mostrada [s]

for k = 1:2
    S = load(fullfile('..', 'data', 'l11', ficheiros{k}));
    res = S.res;
    i = res.t <= tMax;
    fig = nova_figura_classica(0.49*LT, 1.5);
    hold on
    plot(res.t(i), res.r(i), '--', 'Color', 'k', 'LineWidth', 0.5)
    plot(res.t(i), res.yraw(i), '-', 'Color', AZUL, 'LineWidth', 0.5)
    xlim([0 tMax]), ylim([-30 40]), xticks(0:2:14), yticks(-30:10:30)
    xlabel('Time [s]'), ylabel('Tip angle [\circ]')
    legend({'r', 'y'}, 'Location', 'north', 'NumColumns', 2)
    guarda_figura_classica(fig, fullfile(pasta, nomes{k}))
end
