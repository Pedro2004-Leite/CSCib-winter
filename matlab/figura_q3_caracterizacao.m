%% Figuras 7 e 8 do relatorio (pergunta 3.7): Bode e resposta ao degrau
% Mesmo estilo das restantes figuras (ver nova_figura_classica.m). Usa os
% polinomios ARMAX [6 2 1 1] do relatorio (3.6) e repoe o integrador.
% Grava PNG a 600 dpi em ../results/figuras_q3_simples. Correr em matlab/.

pasta = fullfile('..', 'results', 'figuras_q3_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
AZUL = [0 0.4470 0.7410];
LARANJA = [0.8500 0.3250 0.0980];
CINZA = [0.45 0.45 0.45];
LT = 6.27;                       % largura do texto [in]

Ts = 0.02;
Az = [1 -1.324377 -0.669479 1.595011 0.094232 -1.073020 0.433759];
Bz = [0 0.090530 -0.183486];
den = conv(Az, [1 -1]);
num = [Bz zeros(1, numel(den) - numel(Bz))];
G = tf(num, den, Ts);

%% Bode de -G(z): o ganho da planta e negativo
w = unique(logspace(-1, log10(pi/Ts*0.9999), 3000));
[mag, fase] = bode(-G, w);
mag = 20*log10(mag(:)); fase = fase(:);
fase = fase - 360*round((fase(1) + 90)/360);

fig = nova_figura_classica(0.92*LT, 3.0);
delete(fig.Children)
tl = tiledlayout(fig, 2, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
ax1 = nexttile(tl);
semilogx(w, mag, 'Color', AZUL, 'LineWidth', 0.5)
xlim([0.1 pi/Ts]), ylim([-40 60]), yticks(-40:20:60)
ylabel('Magnitude [dB]'), xticklabels({})
ax2 = nexttile(tl);
semilogx(w, fase, 'Color', AZUL, 'LineWidth', 0.5)
xlim([0.1 pi/Ts]), ylim([-450 0]), yticks(-450:90:0)
ylabel('Phase [\circ]'), xlabel('Frequency [rad/s]')
linkaxes([ax1 ax2], 'x')
fprintf('mag %.1f %.1f; fase %.0f %.0f\n', min(mag), max(mag), min(fase), max(fase))
S = allmargin(-G); disp(S)
guarda_figura_classica(fig, fullfile(pasta, 'q3_bode'))

%% Resposta a um degrau de 1 V
% Equivalente continuo (bloqueador de ordem zero) do modelo: da curvas suaves
% que passam exatamente nas amostras do modelo discreto, sem interpolar pontos.
Gc = d2c(G, 'zoh');
tc = (0:0.001:1)';
yc = step(Gc, tc);
vc = impulse(Gc, tc);            % derivada da resposta ao degrau
yd = step(G, (0:Ts:1)');
fprintf('erro nas amostras: %.2e\n', max(abs(yd - yc(1:20:end))))

fig = nova_figura_classica(0.85*LT, 2.2);
delete(fig.Children)
tl = tiledlayout(fig, 1, 2, 'Padding', 'tight', 'TileSpacing', 'compact');
nexttile(tl)
plot(tc, vc, 'Color', AZUL, 'LineWidth', 0.8)
xlim([0 1]), ylim([-110 15]), xticks(0:0.25:1), yticks(-100:25:0)
xlabel('Time [s]'), ylabel('Tip speed [\circ/s]')
nexttile(tl)
n = tc <= 0.12 + 1e-9;
plot(tc(n), yc(n), 'Color', AZUL, 'LineWidth', 0.8)
hold on
yline(0, '-', 'Color', CINZA, 'LineWidth', 0.5)
xlim([0 0.12]), ylim([-1.4 0.4]), xticks(0:0.04:0.12), yticks(-1.2:0.4:0.4)
xlabel('Time [s]'), ylabel('Tip angle [\circ]')
[ym, im] = max(yc(n));
fprintf('max inverso %.3f em %.3f s; vel final %.2f; vel min %.1f max %.1f\n', ym, tc(im), vc(end), min(vc), max(vc))
guarda_figura_classica(fig, fullfile(pasta, 'q3_step'))
