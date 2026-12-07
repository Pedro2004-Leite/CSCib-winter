%% Figuras do relatorio (4.3 e 4.4): root-square locus em R e em Rv
% Mesmo estilo das restantes figuras (ver nova_figura_classica.m). Usa o
% modelo ARMAX [6 2 1 1] do relatorio (3.6) com o integrador reposto.
% Controlador: Q = C'C, R variavel. Observador: Qw = 100 I, Rv variavel.
% Grava PNG a 600 dpi em ../results/figuras_q4_simples. Correr em matlab/.

pasta = fullfile('..', 'results', 'figuras_q4_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end

Az = [1 -1.324377 -0.669479 1.595011 0.094232 -1.073020 0.433759];
Bz = [0 0.090530 -0.183486];
den = conv(Az, [1 -1]);  n = numel(den) - 1;
A = [-den(2:end); eye(n-1) zeros(n-1, 1)];
B = [1; zeros(n-1, 1)];
C = [Bz(2:end) zeros(1, n - numel(Bz) + 1)];
polos = roots(den);
zeros_ = [roots(Bz(2:end)); zeros(n - 2, 1)];

pesos = logspace(-8, 8, 6000);
pc = complex(zeros(n, numel(pesos)));  po = pc;
for i = 1:numel(pesos)
    [~, K] = idare(A, B, C'*C, pesos(i));
    pc(:,i) = eig(A - B*K);
    po(:,i) = polos_obs(A, C, pesos(i));
end
[~, K] = idare(A, B, C'*C, 110);
escolhido_c = eig(A - B*K);
escolhido_o = polos_obs(A, C, 0.1);
mostra('R = 110', escolhido_c)
mostra('Rv = 0.1', escolhido_o)

desenha(pc, polos, zeros_, escolhido_c, 'Closed-loop poles', 'R = 110', ...
    fullfile(pasta, 'q4_rsl_R'))
desenha(po, polos, [], escolhido_o, 'Observer poles', 'R_v = 0.1', ...
    fullfile(pasta, 'q4_rsl_Rv'))

function p = polos_obs(A, C, Rv)
n = size(A, 1);
P = idare(A', C', 100*eye(n), Rv);
M = P*C'/(C*P*C' + Rv);
p = eig(A - M*C*A);
end

function mostra(nome, p)
[~, i] = sort(abs(p), 'descend');  p = p(i);
fprintf('%s:', nome), fprintf(' %.3f%+.3fi(%.3f)', [real(p) imag(p) abs(p)].'), fprintf('\n')
end

function desenha(lugar, polos, zs, escolhido, nome, marca, ficheiro)
AZUL = [0 0.4470 0.7410];  LARANJA = [0.8500 0.3250 0.0980];
CINZENTO = [0.72 0.72 0.72];
LT = 6.27;
fig = nova_figura_classica(0.49*LT, 3.0);
delete(fig.Children)             % eixos em posicao fixa, iguais nas duas figuras
ax = axes(fig, 'Units', 'inches', 'Position', [0.48 0.99 2.52 1.96]);
hold(ax, 'on')
w = linspace(0, 2*pi, 400);
plot(cos(w), sin(w), '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 0.4, ...
    'HandleVisibility', 'off')
esp = 1./lugar(abs(lugar) > 0.05);
plot(real(esp), imag(esp), '.', 'Color', CINZENTO, 'MarkerSize', 2.5)
plot(real(lugar(:)), imag(lugar(:)), '.', 'Color', AZUL, 'MarkerSize', 3)
h1 = plot(nan, nan, '-', 'Color', CINZENTO, 'LineWidth', 1);   % so para a legenda
h2 = plot(nan, nan, '-', 'Color', AZUL, 'LineWidth', 1);
h3 = plot(real(polos), imag(polos), 'x', 'Color', 'k', 'MarkerSize', 6, 'LineWidth', 0.8);
h = [h2 h3];  txt = {nome, 'Open-loop poles'};
if ~isempty(zs)
    h(end+1) = plot(real(zs), imag(zs), 'o', 'Color', 'k', 'MarkerSize', 5.5, 'LineWidth', 0.8);
    txt{end+1} = 'Open-loop zeros';
end
h(end+1) = plot(real(escolhido), imag(escolhido), 'o', 'MarkerSize', 4.2, ...
    'MarkerFaceColor', LARANJA, 'MarkerEdgeColor', LARANJA);
txt{end+1} = marca;
h(end+1) = h1;  txt{end+1} = 'Mirror roots (1/z)';
axis equal, xlim([-1.3 2.3]), ylim([-1.4 1.4]), xticks(-1:1:2), yticks(-1:0.5:1)
xlabel('Re z'), ylabel('Im z')
lg = legend(h, txt, 'NumColumns', 2);
drawnow
lg.Units = 'inches';
lg.Position(1:2) = [0.48 + (2.52 - lg.Position(3))/2, 0.52 - lg.Position(4)];
ax.Position = [0.48 0.99 2.52 1.96];
guarda_figura_classica(fig, ficheiro)
end
