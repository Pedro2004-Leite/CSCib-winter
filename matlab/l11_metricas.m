% L11_METRICAS  Sobreelevacao, assentamento e erro estacionario de todos os ensaios l10_*.mat
%
% Le os ficheiros gravados pelo l10_run.m (struct res), calcula as metricas em cada
% degrau da onda quadrada de referencia e junta tudo numa tabela (uma linha por ensaio).
%
% Definicoes (iguais para todos os ensaios, para a comparacao ser justa):
%   Degrau        cada transicao da referencia a partir da 2.a. O 1.o semiperiodo e o
%                 arranque desde o repouso e nao entra. Cada metrica e a media dos degraus.
%   Sobreelevacao quanto y passa alem de r, em % do salto |dr|, no sentido do degrau.
%   Assentamento  tempo desde o degrau ate y ficar dentro de +-banda*|dr| do valor final
%                 de y no semiperiodo. NaN se nunca assenta antes do degrau seguinte.
%   Subida        10% a 90% da variacao de y (de y antes do degrau ate ao valor final).
%   Erro estac.   media de (r - y) nos ultimos jan_reg do semiperiodo, com o sinal do
%                 degrau: positivo = y fica aquem de r. Em graus e em % de |dr|.
%   Pico de u     max |u| no ensaio todo [V].  Ruido de u: desvio padrao de u no regime [V].
% Margens (Gm_dB, Pm_graus) e frequencia de cruzamento (wc_rad_s): calculadas no MODELO
% identificado, com o K e o M de cada ensaio; ganho de malha em u, Lg = -Gp*Gc (como no l9_lqg.m).
% Nao sao medidas na planta.

%% Escolher
pasta   = '';             % pasta com os .mat (caminho absoluto ou relativo ao script); '' = pasta do script
padrao  = 'l10_*.mat';    % ficheiros a analisar nessa pasta
modelo  = '../models/final.mat';   % A B C D do modelo identificado (relativo ao script, ou absoluto)
banda   = 0.02;           % banda de assentamento, fracao de |dr|
jan_reg = 0.2;            % fracao final do semiperiodo usada como "regime"
grafico = true;           % sobrepor y de todos os ensaios
guardar = 'l11_metricas.csv';   % gravado na pasta dos dados; '' para nao guardar

%% Calcular
if ~isfile(modelo), modelo = fullfile(fileparts(mfilename('fullpath')), modelo); end
if ~isfile(modelo), error('Modelo nao encontrado: %s', modelo), end
F = load(modelo);  A = F.A; B = F.B; C = F.C; D = F.D;
I = eye(size(A, 1));
if isempty(pasta), pasta = fileparts(mfilename('fullpath')); end
if ~isfolder(pasta), pasta = fullfile(fileparts(mfilename('fullpath')), pasta); end
if ~isfolder(pasta), error('Pasta nao encontrada: %s', pasta), end
fich  = dir(fullfile(pasta, padrao));
if isempty(fich), error('Nenhum ficheiro %s em %s', padrao, pasta), end

linhas = [];
nomes  = strings(0, 1);
for i = 1:numel(fich)
    S = load(fullfile(fich(i).folder, fich(i).name));
    res = S.res;
    t = res.t(:); y = res.yraw(:); u = res.u(:);
    r = referencia(res, t);

    salto = abs(diff(r)) > 0.5 * max(abs(r));
    ini = find(salto) + 1;                     % 1.a amostra depois de cada degrau
    fim = [ini(2:end) - 1; numel(t)];
    ant = [1; ini(1:end-1)];                   % inicio do semiperiodo anterior
    % semiperiodo anterior de cada degrau: ant:ini-1

    M = nan(numel(ini), 5);                    % Mp, ts, tr, ess, ruido_u
    for k = 1:numel(ini)
        s  = ini(k):fim(k);
        sp = ant(k):ini(k)-1;
        if numel(s) < 10 || numel(sp) < 10, continue, end   % semiperiodo curto demais
        dr = r(s(1)) - r(sp(end));  sg = sign(dr);
        nreg = max(2, round(jan_reg * numel(s)));
        sr   = s(end-nreg+1:end);
        spr  = sp(max(1, end-max(2, round(jan_reg*numel(sp)))+1):end);
        yb   = mean(y(spr));                   % y antes do degrau
        yf   = mean(y(sr));                    % valor final de y

        M(k,1) = max(0, max(sg * (y(s) - r(s(1))))) / abs(dr) * 100;      % Mp [%]
        fora = find(abs(y(s) - yf) > banda * abs(dr), 1, 'last');
        if isempty(fora), M(k,2) = 0;
        elseif fora < numel(s), M(k,2) = t(s(fora+1)) - t(s(1));          % ts [s]
        end
        if abs(yf - yb) > 0.5 * abs(dr)                                    % tr [s]
            yn = (y(s) - yb) / (yf - yb);
            i10 = find(yn >= 0.1, 1);  i90 = find(yn >= 0.9, 1);
            if ~isempty(i10) && ~isempty(i90), M(k,3) = t(s(i90)) - t(s(i10)); end
        end
        M(k,4) = mean(sg * (r(sr) - y(sr)));                              % ess [graus]
        M(k,5) = std(u(sr));                                              % ruido u [V]
    end
    m = mean(M, 1, 'omitnan');
    % Margens no modelo, com o K e o M deste ensaio (observador corrente, ganho de malha em u)
    K = res.K;  Mk = res.M;
    Gc = ss((A-B*K)*(I-Mk*C), (A-B*K)*Mk, -K*(I-Mk*C), -K*Mk, res.Ts);
    Lg = -ss(A, B, C, D, res.Ts) * Gc;
    [Gm, Pm, ~, Wcp] = margin(Lg);
    linhas = [linhas; res.R, res.Rv, res.w2, res.prefilter, res.r_amp, ...
        m(1), m(2), m(3), m(4), 100*m(4)/(2*res.r_amp), max(abs(u)), m(5), sum(~isnan(M(:,2))), 20*log10(Gm), Pm, Wcp]; %#ok<AGROW>
    nomes(end+1, 1) = string(fich(i).name); %#ok<SAGROW>
end

T = array2table(linhas, 'VariableNames', {'R','Rv','w2','prefiltro','r_amp', ...
    'Mp_pct','ts_s','tr_s','ess_graus','ess_pct','u_pico_V','u_ruido_V','n_assentou','Gm_dB','Pm_graus','wc_rad_s'});
T.ficheiro = nomes;
T = sortrows(T, {'prefiltro','R','Rv'}, {'descend','ascend','ascend'});
disp(T)
if ~isempty(guardar), writetable(T, fullfile(pasta, guardar)), end

%% Grafico
if grafico
    figure('Name', 'Ensaios'); hold on
    for i = 1:numel(fich)
        S = load(fullfile(fich(i).folder, fich(i).name));
        plot(S.res.t, S.res.yraw, 'LineWidth', 1.1, 'DisplayName', ...
            sprintf('R=%g, Rv=%g', S.res.R, S.res.Rv))
    end
    plot(S.res.t, referencia(S.res, S.res.t(:)), 'k--', 'DisplayName', 'r')
    grid on, xlabel('Tempo [s]'), ylabel('y [graus]'), legend('Location', 'best')
end

%% Referencia usada no ensaio
function r = referencia(res, t)
    % 1) coluna 4 do registo, se o modelo a gravou (Mux: u, thetae, alphae, r, ...)
    d = res.dados;  r = [];
    if isstruct(d) && isfield(d, 'signals') && size(d.signals.values, 2) >= 4
        c = d.signals.values(:, 4);
        if numel(c) == numel(t) && abs(max(abs(c)) - res.r_amp) < 1e-6 * res.r_amp + 1e-9
            r = c(:);
        end
    end
    % 2) senao, reconstroi a onda quadrada (comeca em +r_amp, como o Signal Generator)
    if isempty(r)
        r = res.r_amp * sign(sin(2*pi*res.r_freq*t + 1e-9));
        warning('l11_metricas:ref', 'Referencia reconstruida (nao ha coluna 4 em dados)')
    end
end
