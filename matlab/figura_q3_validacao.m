%% Figuras 9 e 10 do relatorio (pergunta 3.8): validacao do modelo
% Mesmo estilo das restantes figuras (ver nova_figura_classica.m). Usa os
% polinomios ARMAX [6 2 1 1] do relatorio (3.6) e a experiencia de validacao.
% Grava PNG a 600 dpi em ../results/figuras_q3_simples. Correr em matlab/.

pasta = fullfile('..', 'results', 'figuras_q3_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
AZUL = [0 0.4470 0.7410];
LARANJA = [0.8500 0.3250 0.0980];
CINZENTO = [0.72 0.72 0.72];
LT = 6.27;  LARG = 0.49*LT;  ALT = 2.35;      % lado a lado [in]

Ts = 0.02;  af = 0.8;  Kp = -32.99;  Ke = 3.9675;
Az = [1 -1.324377 -0.669479 1.595011 0.094232 -1.073020 0.433759];
Bz = [0 0.090530 -0.183486];
n0 = round(5/Ts) + 1;                          % descarta os primeiros 5 s

V = load('../data/exp2_val_1V.mat');
sv = V.dados.signals.values;
u = sv(:,1);
y = sv(:,2)*Kp + sv(:,3)*Ke;                   % angulo da ponta [graus]
ajuste = @(a, b) 100*(1 - norm(a - b)/norm(a - mean(a)));

%% Saida diferenciada e filtrada (condicoes iniciais estimadas, como no compare)
yf = filter((1-af)*[1 -1], [1 -af], y);
yv = detrend(yf(n0:end));
uv = detrend(u(n0:end));
ys = filter(Bz, Az, uv);
N = numel(yv);  n = numel(Az) - 1;
H = zeros(N, n);
for i = 1:n
    zi = zeros(n, 1); zi(i) = 1;
    H(:,i) = filter(1, Az, zeros(N, 1), zi);
end
ys = ys + H*(H\(yv - ys));
t = (0:N-1)'*Ts;
f1 = ajuste(yv, ys);

fig = nova_figura_classica(LARG, ALT);
plot(t, yv, 'Color', CINZENTO, 'LineWidth', 0.9)
hold on
plot(t, ys, 'Color', AZUL, 'LineWidth', 0.5)
xlim([0 35]), xticks(0:5:35), ylim([-2.5 3.4]), yticks(-2:1:2)
xlabel('Time [s]'), ylabel('Filtered output [\circ]')
legend('Measured', 'Model', 'Location', 'north', 'NumColumns', 2)
guarda_figura_classica(fig, fullfile(pasta, 'q3_val_filtrada'))

%% Angulo da ponta, com o integrador reposto
ya = y(n0:end) - y(n0);                        % comeca no angulo do modelo
sim = filter(Bz, conv(Az, [1 -1]), u(n0:end));
f2 = ajuste(ya, sim);

fig = nova_figura_classica(LARG, ALT);
plot(t, ya, 'Color', LARANJA, 'LineWidth', 0.5)
hold on
plot(t, sim, 'Color', AZUL, 'LineWidth', 0.5)
xlim([0 35]), xticks(0:5:35), ylim([-200 260]), yticks(-200:100:200)
xlabel('Time [s]'), ylabel('Tip angle [\circ]')
legend('Measured', 'Model', 'Location', 'north', 'NumColumns', 2)
guarda_figura_classica(fig, fullfile(pasta, 'q3_val_angulo'))

fprintf('Ajuste filtrada %.2f %%, angulo %.2f %%\n', f1, f2)
fprintf('limites: yv %.2f %.2f; ya %.0f %.0f; sim %.0f %.0f\n', min(yv), max(yv), min(ya), max(ya), min(sim), max(sim))
