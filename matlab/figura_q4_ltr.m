%% Tabela da 4.4: margens da malha LQR e das malhas LQG para varios Rv
% Mesmo modelo e pesos de figura_q4_rsl.m. Correr em matlab/.
Az = [1 -1.324377 -0.669479 1.595011 0.094232 -1.073020 0.433759];
Bz = [0 0.090530 -0.183486];
den = conv(Az, [1 -1]);  n = numel(den) - 1;  Ts = 0.02;
A = [-den(2:end); eye(n-1) zeros(n-1, 1)];
B = [1; zeros(n-1, 1)];
C = [Bz(2:end) zeros(1, n - numel(Bz) + 1)];
G = ss(A, B, C, 0, Ts);
[~, K] = idare(A, B, C'*C, 110);
mostra('LQR', ss(A, B, K, 0, Ts))
I = eye(n);
for Rv = [1000 0.1 0.001]
    P = idare(A', C', 100*I, Rv);
    M = P*C'/(C*P*C' + Rv);
    H = ss((A - B*K)*(I - M*C), (A - B*K)*M, K*(I - M*C), K*M, Ts);
    mostra(sprintf('LQG Rv = %g', Rv), H*G)
end

function mostra(nome, L)
[gm, pm] = margin(L);
fprintf('%s: GM %.1f dB, PM %.1f deg, estavel %d\n', nome, 20*log10(gm), pm, isstable(feedback(L, 1)))
end
