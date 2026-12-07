%% Metricas da 4.7 medidas na planta (Tabelas 8 e 9 do relatorio)
% Ensaios L11 (sem integrador) e LQI, todos com R = 110, Rv = 0.1, Qw = 100 I,
% referencia quadrada de +-20 graus a 0.2 Hz. Para cada meio periodo completo
% (os 7 degraus completos, de t = 2.5 s a 17.5 s) mede-se, relativamente ao valor em
% regime do meio periodo anterior: tempo a 90 % do degrau, tempo de
% estabelecimento a 5 %, sobre-elevacao e erro em regime (media do erro nos
% ultimos 0.5 s). Mostra a media dos meios periodos. A banda a -3 dB vem de
% results/l12_freqresp/freqresp.csv (interpolacao em log f). Correr em matlab/.

ficheiros = {'../data/l11/l10_R110_Rv0p1_Qw100.mat', ...
    '../data/lqi/lqi_R110_Rv0p1_Qw100_qi0p005.mat', ...
    '../data/lqi/lqi_R110_Rv0p1_Qw100_qi0p05.mat'};
nomes = {'sem integrador', 'qi = 0.005', 'qi = 0.05'};
for k = 1:numel(ficheiros)
    res = load(ficheiros{k}).res;
    t = res.t(:);  y = res.yraw(:);  r = res.r(:);
    M = nan(0, 4);
    for t0 = 2.5*(1:7)                      % inicio de cada meio periodo
        m = t >= t0 & t < t0 + 2.5;
        yy = y(m);  tt = t(m) - t0;  rf = r(find(m, 1, 'last'));
        ys = mean(y(t >= t0 - 0.5 & t < t0));   % regime anterior
        passo = rf - ys;
        prog = (yy - ys)/passo;
        t90 = tt(find(prog >= 0.9, 1));
        mau = find(abs(yy - rf) > 0.05*abs(passo), 1, 'last');
        ts = tt(mau + 1);
        sobe = 100*max(0, max(sign(passo)*(yy - rf)))/abs(passo);
        erro = abs(mean(rf - y(t >= t0 + 2 & t < t0 + 2.5)));
        M(end+1, :) = [t90 ts sobe erro]; %#ok<AGROW>
    end
    fprintf('%-15s t90 %.2f s, ts %.2f s, sobre-elevacao %.1f %%, erro %.2f graus\n', ...
        nomes{k}, mean(M))
end
T = readtable('../results/l12_freqresp/freqresp.csv');
g = T.Gain_dB;  f = T.f_Hz;
i = find(g(2:end) < -3 & g(1:end-1) >= -3, 1) + 1;
fprintf('banda -3 dB: %.2f Hz\n', 10^interp1(g([i-1 i]), log10(f([i-1 i])), -3))
