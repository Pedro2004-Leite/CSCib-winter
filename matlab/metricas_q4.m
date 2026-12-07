%% Metricas da 4.7: previsao do modelo linear para o angulo sem filtro
% Controlador do relatorio (Q = C'C, R = 110, pre-filtro). O modelo da 3.6
% da o angulo ja filtrado; divide-se pelo passa-baixo (af = 0.8) para
% comparar com o angulo medido. Correr em matlab/.
Az = [1 -1.324377 -0.669479 1.595011 0.094232 -1.073020 0.433759];
Bz = [0 0.090530 -0.183486];
den = conv(Az, [1 -1]);  n = numel(den) - 1;  Ts = 0.02;  af = 0.8;
A = [-den(2:end); eye(n-1) zeros(n-1, 1)];
B = [1; zeros(n-1, 1)];
C = [Bz(2:end) zeros(1, n - numel(Bz) + 1)];
[~, K] = idare(A, B, C'*C, 110);
N = 1/(C/(eye(n) - A + B*K)*B);
T = ss(A - B*K, B*N, C, 0, Ts) * tf([1 -af], [1-af 0], Ts);
[y, t] = step(T, (0:Ts:3)');
fprintf('t90 %.2f s, estabelecimento 5%% %.2f s, sobre-elevacao %.1f %%, inversa %.1f %%\n', ...
    t(find(y > 0.9, 1)), t(find(abs(y - 1) > 0.05, 1, 'last') + 1), 100*(max(y) - 1), 100*min(y))
fprintf('banda %.2f Hz, Nbar %.4f V/grau, erro limite da zona morta %.2f graus\n', ...
    bandwidth(T)/(2*pi), N, 0.22/abs(N))
