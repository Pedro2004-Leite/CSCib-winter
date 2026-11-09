%% L10 - Correr o modelo LQG e gravar o ensaio
% Uso: editar o bloco "1. ESCOLHER" e carregar em Run. Nada mais precisa de ser mexido.
%
% O que faz:
%   1. Carrega o modelo identificado (A B C D) do ficheiro MODELO; Ts, Kp, Ke e af
%      sao constantes escritas abaixo.
%   2. Calcula K (dlqr, Q = C'C, peso R), M (dlqe, Qw = w2*I, peso Rv) e Nbar.
%   3. Poe no workspace as variaveis que os blocos do modelo usam.
%   4. Corre o modelo e le o registo.
%   5. Grava o ensaio com o nome dos pesos escolhidos, por exemplo
%      l10_R100_Rv1_Qw100.mat (e a variavel res_R100_Rv1_Qw100 no workspace).
%
% CONVENCAO DE NOMES - o que o modelo do laboratorio deve usar
%   Modelo Simulink        l10_rt
%   Registo (To Workspace) dados   Structure With Time, colunas [u thetae alphae]
%                                  u = comando [V], thetae = potenciometro [V],
%                                  alphae = extensometro [V]
%                                  (colunas seguintes opcionais: r, y, xh...; ficam em res.dados)
%   Variaveis nos blocos (postas no workspace por este script):
%     A B C D      modelo identificado (Phi, Gamma, H, 0): blocos Gain 'Matrix(K*u)'
%     M K Nbar     observador, realimentacao e pre-filtro (Figura 11).
%                  Nbar ja vem a 1 se prefilter = false
%     Ts           periodo de amostragem [s]
%     Kp Ke        ganhos dos sensores [graus/V]:  y = Kp*thetae + Ke*alphae
%     af           polo do passa-baixo da saida (1-af)/(1-af z^-1)
%     r_amp r_freq amplitude [graus] e frequencia [Hz] do Signal Generator (quadrada)
%     T_stop       duracao do ensaio [s] (Stop time do modelo)

%% 1. ESCOLHER (so isto se edita)
R         = 100;          % peso do comando no LQ  (L8, Q = C'C)
Rv        = 1;            % peso do ruido de medida no Kalman  (L9)
w2        = 100;          % Qw = w2*I, ruido de processo no Kalman  (L9)
prefilter = true;         % true: r entra por Nbar;  false: ganho 1 (L11.3)

r_amp     = 5;            % amplitude da referencia [graus]
r_freq    = 0.2;          % frequencia da onda quadrada [Hz]
T_stop    = 20;           % duracao do ensaio [s]

Ts        = 0.02;         % periodo de amostragem [s]
Kp        = -32.99;       % potenciometro [graus/V]
Ke        = 3.9675;       % extensometro [graus/V]
af        = 0.8;          % polo do passa-baixo da saida

MODELO    = 'final.mat';  % ficheiro com A B C D (modelo identificado), na pasta deste script
modelo    = 'l10_rt';     % nome do modelo Simulink
registo   = 'dados';      % nome da variavel que o modelo regista
colunas   = [1 2 3];      % colunas de [u thetae alphae] nessa variavel
grafico   = true;         % desenhar y e u no fim

%% 2. Modelo e projeto
pasta = fileparts(mfilename('fullpath'));
S = load(fullfile(pasta, MODELO));
A = S.A; B = S.B; C = S.C; D = S.D;
if isfield(S, 'Ts') && S.Ts ~= Ts
    warning('Ts do ficheiro (%g) diferente do escrito aqui (%g)', S.Ts, Ts)
end
n = size(A, 1);

K = dlqr(A, B, C'*C, R);                         % L8
M = dlqe(A, eye(n), C, w2*eye(n), Rv);           % L9
N = [A - eye(n), B; C, 0] \ [zeros(n, 1); 1];    % (8.73) Franklin
Nbar = N(end) + K*N(1:n);
if ~prefilter, Nbar = 1; end

if any(abs(eig(A - B*K)) >= 1), error('A-BK instavel'), end
if any(abs(eig((eye(n) - M*C)*A)) >= 1), error('observador instavel'), end

%% 3. Nome do ensaio, a partir dos pesos escolhidos
fmt = @(x) strrep(strrep(strrep(sprintf('%g', x), '.', 'p'), '-', 'm'), '+', '');
etiqueta = sprintf('R%s_Rv%s_Qw%s', fmt(R), fmt(Rv), fmt(w2));
if ~prefilter, etiqueta = [etiqueta '_sempf']; end
nome_var = ['res_' etiqueta];
ficheiro = fullfile(pasta, ['l10_' etiqueta '.mat']);
k = 1;                                           % nao escrever por cima de ensaios anteriores
while exist(ficheiro, 'file')
    k = k + 1;
    nome_var = sprintf('res_%s_%d', etiqueta, k);
    ficheiro = fullfile(pasta, sprintf('l10_%s_%d.mat', etiqueta, k));
end
fprintf('Ensaio %s\n  K = %s\n  M'' = %s\n  Nbar = %.4g, r = %g graus @ %g Hz, T = %g s\n', ...
    nome_var, mat2str(K, 4), mat2str(M', 4), Nbar, r_amp, r_freq, T_stop)

%% 4. Correr
if ~bdIsLoaded(modelo), load_system(modelo); end
eval(['clear ' registo])
so = sim(modelo);
if isa(so, 'Simulink.SimulationOutput') && ismember(registo, so.who)
    d = so.get(registo);              % versoes recentes devolvem o registo aqui
else
    d = eval(registo);                % versoes antigas deixam-no no workspace
end

% Tempo e sinais, qualquer que seja o formato do registo
if isa(d, 'timeseries')
    t = d.Time(:); v = squeeze(d.Data);
    if size(v, 1) ~= numel(t), v = v.'; end
elseif isstruct(d)
    t = d.time(:); v = d.signals.values;
elseif isnumeric(d)                   % Array: sem tempo, assume passo Ts
    v = d; t = (0:size(d, 1)-1)' * Ts;
else
    error('Formato de registo nao suportado: use Structure With Time, timeseries ou Array')
end
v = v(:, colunas);

%% 5. Gravar
res = struct('t', t, 'u', v(:,1), 'thetae', v(:,2), 'alphae', v(:,3), ...
    'yraw', Kp*v(:,2) + Ke*v(:,3), 'R', R, 'Rv', Rv, 'w2', w2, ...
    'prefilter', prefilter, 'K', K, 'M', M, 'Nbar', Nbar, ...
    'r_amp', r_amp, 'r_freq', r_freq, 'Ts', Ts, 'dados', d);
eval([nome_var ' = res;'])
save(ficheiro, 'res')
fprintf('Gravado %s (variavel res_... = %s)\n', ficheiro, nome_var)

if grafico
    figure('Name', nome_var);
    ax1 = subplot(2, 1, 1); plot(res.t, res.yraw, 'LineWidth', 1.2), grid on
    ylabel('Kp\theta_e + Ke\alpha_e [graus]')
    ax2 = subplot(2, 1, 2); plot(res.t, res.u, 'LineWidth', 1.2), grid on
    ylabel('u [V]'), xlabel('Tempo [s]'), linkaxes([ax1 ax2], 'x')
end
