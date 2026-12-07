%% Figura 4 do relatorio (Q3): efeito da amplitude da onda quadrada
% Mesmo estilo das Figs. 1, 3 e 5 (ver nova_figura_classica.m). Variacao do
% angulo do eixo para cada amplitude. Escreve tambem a zona morta, estimada
% pela reta velocidade-amplitude dos ensaios de 0.3, 1 e 1.5 V (valor citado
% no texto).
% Dados: ../data/exp2_quad_*V.mat. Grava PNG a 600 dpi em
% ../results/figuras_q3_simples. Correr a partir da pasta matlab.

pasta = fullfile('..', 'results', 'figuras_q3_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end

Kp = -32.99;                      % potenciometro [graus/V]
amps = [0.15 0.2 0.3 1 1.5];      % amplitudes ensaiadas [V]
LT = 6.27;                        % largura do texto [in]
ALT = 2.05;                       % altura [in]
CORES = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; ...
         0.4940 0.1840 0.5560; 0.4660 0.6740 0.1880];   % cores classicas

%% Variacao do angulo do eixo no tempo
fig = nova_figura_classica(0.8*LT, ALT);
hold on
vel = zeros(size(amps));
% Do maior para o menor, para as cores seguirem a ordem por omissao como nas
% outras figuras do relatorio (azul, laranja, amarelo, roxo, verde)
ordem = numel(amps):-1:1;
for i = 1:numel(ordem)
    k = ordem(i);
    S = load(sprintf('../data/exp2_quad_%gV.mat', amps(k)));
    t = S.dados.time;
    v = S.dados.signals.values;
    ang = (v(:,2) - v(1,2))*Kp;           % variacao do angulo do eixo [graus]
    m = t <= 5;
    estilo = '-';
    if amps(k) == 0.15, estilo = '--'; end   % deixa ver a de 0.2 V por baixo
    plot(t(m), ang(m), estilo, 'Color', CORES(i,:), 'LineWidth', 0.5)
    j = t >= 0.5 & t <= 1.1;              % parte a velocidade constante
    p = polyfit(t(j), v(j,2), 1);
    vel(k) = p(1)*Kp;                     % velocidade do eixo [graus/s]
end
xlim([0 5]), ylim([-30 230]), xticks(0:5), yticks(0:50:150)
xlabel('Time [s]'), ylabel('Shaft angle change [\circ]')
nomes = arrayfun(@(a) sprintf('\\pm%g V', a), amps(ordem), 'UniformOutput', false);
legend(nomes, 'Location', 'north', 'NumColumns', 5)
guarda_figura_classica(fig, fullfile(pasta, 'q3_amplitude_tempo'))

%% Zona morta
pf = polyfit(amps(3:end), vel(3:end), 1);  % reta pelos pontos fora da zona morta
fprintf('Zona morta: %.3f V\n', -pf(2)/pf(1))
fprintf('Velocidade do eixo: %s graus/s\n', mat2str(vel, 4))
