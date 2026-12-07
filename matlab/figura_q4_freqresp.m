%% Figura do relatorio (4.5): resposta em frequencia medida da malha fechada
% Mesmo estilo do Bode em malha aberta (figura_q3_caracterizacao.m).
% Le os valores calculados por l12_freqresp.m e mostra ate 6 Hz (acima a
% saida esta ao nivel do ruido). Grava PNG a 600 dpi em
% ../results/figuras_q4_simples. Correr em matlab/.

pasta = fullfile('..', 'results', 'figuras_q4_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
AZUL = [0 0.4470 0.7410];
LT = 6.27;                       % largura do texto [in]

T = readtable(fullfile('..', 'results', 'l12_freqresp', 'freqresp.csv'));
T = T(T.f_Hz <= 6, :);

fig = nova_figura_classica(0.66*LT, 3.11);
delete(fig.Children)
tl = tiledlayout(fig, 2, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
ax1 = nexttile(tl);
semilogx(T.f_Hz, T.Gain_dB, '-o', 'Color', AZUL, 'LineWidth', 0.5, 'MarkerSize', 2.8)
ylim([-25 5]), yticks(-20:10:0), ylabel('Magnitude [dB]'), xticklabels({})
ax2 = nexttile(tl);
semilogx(T.f_Hz, T.Phase_deg, '-o', 'Color', AZUL, 'LineWidth', 0.5, 'MarkerSize', 2.8)
ylim([-360 0]), yticks(-360:90:0), ylabel('Phase [\circ]'), xlabel('Frequency [Hz]')
linkaxes([ax1 ax2], 'x')
set([ax1 ax2], 'XLim', [0.04 7.5], 'XTick', [0.05 0.1 0.2 0.5 1 2 5])
xticklabels(ax2, compose('%g', [0.05 0.1 0.2 0.5 1 2 5])), xtickangle(ax2, 0)
guarda_figura_classica(fig, fullfile(pasta, 'q4_bode_cl'))
