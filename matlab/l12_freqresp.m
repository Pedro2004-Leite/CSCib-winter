%% L12 - Resposta em frequencia experimental da malha fechada (r -> y)
% Ensaios com referencia sinusoidal (amplitude 30 graus), controlador LQG
% com R = 110, Rv = 0.1 e pre-filtro. Ts = 0.02 s.
%
% Ganho: media, sobre todos os periodos, da razao entre as amplitudes de
%        pico da saida e da entrada (metade do pico-a-pico em cada periodo).
% Fase:  para cada passagem por zero de r, atraso dt ate a passagem seguinte
%        de y no mesmo sentido (interpolacao linear, sem offset de y);
%        phi = -360*f*dt, media circular sobre todas as passagens.
% O primeiro periodo de cada ensaio e descartado (transitorio).
% Frequencias >= fN = 1/(2Ts) = 25 Hz sao excluidas: r[k] amostrado e nulo.

clear; close all;
here    = fileparts(mfilename('fullpath'));
datadir = fullfile(here, '..', 'data', 'l12');
outdir  = fullfile(here, '..', 'results', 'l12_freqresp');
if ~exist(outdir, 'dir'), mkdir(outdir); end

files = dir(fullfile(datadir, '*.mat'));
F = []; G = []; P = []; Fz = []; Ts = NaN;
for i = 1:numel(files)
    S = load(fullfile(files(i).folder, files(i).name)); res = S.res;
    t = res.t(:); r = res.r(:); y = res.yraw(:);
    f = res.r_freq; Ts = res.Ts;
    if max(abs(r)) < 1e-9
        fprintf('%5g Hz  %s: r[k] = 0 (aliasing), excluido\n', f, files(i).name);
        Fz(end+1) = f; %#ok<SAGROW>
        continue
    end
    T = 1/f;
    nper = floor(t(end)/T + 1e-9);
    if nper >= 4, tstart = T; else, tstart = 0; end

    % offset/deriva de y: media movel de um periodo centrada em cada amostra
    if nper >= 4
        yd = y - arrayfun(@(ti) mean(y(abs(t - ti) <= T/2 + 1e-9)), t);
    else
        yd = y - mean(y);
    end

    % ganho de amplitude
    ratios = [];
    for k = round(tstart/T):nper-1
        m = t >= k*T - 1e-9 & t <= (k+1)*T + 1e-9;
        ratios(end+1) = (max(y(m)) - min(y(m))) / (max(r(m)) - min(r(m))); %#ok<SAGROW>
    end

    % fase pelas passagens por zero
    z = [];
    for dirn = [1 -1]
        tyall = zc(t, yd, dirn);
        for tr = zc(t, r, dirn)'
            if tr < tstart, continue; end
            ty = tyall(tyall >= tr & tyall < tr + T);
            if ~isempty(ty), z(end+1) = exp(-2j*pi*f*(ty(1) - tr)); end %#ok<SAGROW>
        end
    end
    F(end+1) = f; G(end+1) = mean(ratios); P(end+1) = rad2deg(angle(mean(z))); %#ok<SAGROW>
end

[F, idx] = sort(F); G = G(idx); P = P(idx);
% fase so e conhecida a menos de 360 graus: escolher o ramo continuo
for i = 2:numel(P)
    P(i) = P(i) + 360*round((P(i-1) - P(i))/360);
end

T = table(F(:), G(:), 20*log10(G(:)), P(:), ...
    'VariableNames', {'f_Hz', 'Gain', 'Gain_dB', 'Phase_deg'});
disp(T)
writetable(T, fullfile(outdir, 'freqresp.csv'));

% linhas da tabela LaTeX (frequencias com r[k] = 0 no fim, sem ganho/fase)
Fz = unique(Fz);
fid = fopen(fullfile(outdir, 'freqresp_rows.tex'), 'w');
for i = 1:numel(F)
    fprintf(fid, '    %g & %.3f & $%.1f$ \\\\ \\hline\n', F(i), G(i), P(i));
end
for i = 1:numel(Fz)
    sep = ' \hline'; if i == numel(Fz), sep = ''; end
    fprintf(fid, '    %g & -- & -- \\\\%s\n', Fz(i), sep);
end
fclose(fid);

% resposta em frequencia, so ate 6 Hz (acima a saida esta ao nivel do ruido);
% eixo x com as frequencias medidas igualmente espacadas (nao proporcional)
fmax = 6;
m = F <= fmax; Fp = F(m);
fig = figure('Units', 'pixels', 'Position', [100 100 560 420], 'Color', 'w');
set(fig, 'DefaultAxesFontName', 'DejaVu Sans', 'DefaultTextFontName', 'DejaVu Sans');
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile(tl);
n = 1:numel(Fp);   % frequencias medidas em posicoes equidistantes
plot(ax1, n, 20*log10(G(m)), '-o'); grid(ax1, 'on');
ylabel(ax1, 'Amplitude gain (dB)');
title(ax1, 'Reference (r) to bar tip angle (y)', 'FontName', 'DejaVu Sans');
ax2 = nexttile(tl);
plot(ax2, n, P(m), '-o'); grid(ax2, 'on');
ylabel(ax2, 'Phase (deg)'); xlabel(ax2, 'Frequency (Hz)');
yticks(ax2, -360:45:0);
linkaxes([ax1 ax2], 'x'); xlim(ax1, [0.5 numel(Fp) + 0.5]);
xticks(ax1, n); xticks(ax2, n); xticklabels(ax1, {});
xticklabels(ax2, compose('%g', Fp)); xtickangle(ax2, 0);
exportgraphics(fig, fullfile(outdir, 'q4_freqresp.png'), 'Resolution', 300);

function tc = zc(t, x, dirn)
% instantes (interpolados) das passagens por zero; dirn = +1 subida, -1 descida
a = x(1:end-1)*dirn; b = x(2:end)*dirn;
i = find(a <= 0 & b > 0);
tc = t(i) - x(i).*(t(i+1) - t(i))./(x(i+1) - x(i));
end
