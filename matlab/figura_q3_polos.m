%% Figura 6 do relatorio: polos e zeros do modelo, com os polos numerados
% Mesmo aspeto do pzmap anterior, no azul padrao do MATLAB. Os pares
% conjugados partilham o numero, usado na lista da pergunta 3.7.1.
% Grava PNG a 600 dpi em ../results/figuras_q3_simples. Correr em matlab/.

pasta = fullfile('..', 'results', 'figuras_q3_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
AZUL = [0 0.4470 0.7410];
CINZA = [0.35 0.35 0.35];
LT = 6.27;                                     % largura do texto [in]

Az = [1 -1.324377 -0.669479 1.595011 0.094232 -1.073020 0.433759];
Bz = [0 0.090530 -0.183486];
p = roots(conv(Az, [1 -1]));
z = [roots(Bz(2:end)); 0];                     % zero finito e zero(s) na origem

fig = nova_figura_classica(0.39*LT, 1.93);
th = linspace(0, 2*pi, 400);
plot(cos(th), sin(th), '--', 'Color', CINZA, 'LineWidth', 0.5)
hold on
plot(real(p), imag(p), 'x', 'Color', AZUL, 'MarkerSize', 5, 'LineWidth', 0.9)
plot(real(z), imag(z), 'o', 'Color', AZUL, 'MarkerSize', 4.5, 'LineWidth', 0.9)
% numero, polo (parte imaginaria >= 0) e deslocamento do texto
alvo = [1, 0.738+0.472i, 0.791+0.097i, -0.866+0.376i];
desl = [0.17+0.13i, -0.18+0.03i, -0.19+0.07i, 0.19+0.07i];
for k = 1:4
    q = p(abs(real(p) - real(alvo(k))) < 5e-3 & abs(abs(imag(p)) - imag(alvo(k))) < 5e-3);
    assert(numel(q) == 1 + (k > 1), 'polo %d nao encontrado', k)
    for j = 1:numel(q)
        s = sign(imag(q(j))); if s == 0, s = 1; end
        text(real(q(j)) + real(desl(k)), imag(q(j)) + s*imag(desl(k)), sprintf('%d', k), ...
            'FontSize', 8, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle')
    end
end
axis equal
xlim([-1.1 2.2]), ylim([-1.15 1.15]), xticks(-1:0.5:2), yticks(-1:0.5:1)
xlabel('Real Axis'), ylabel('Imaginary Axis')
guarda_figura_classica(fig, fullfile(pasta, 'q3_polos_num'))
