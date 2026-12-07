%% Figura 2 do relatorio: modelo Simulink das calibracoes, compacto e nitido
% Trabalha sobre uma copia temporaria do modelo (o original nao e alterado),
% reorganiza os blocos para a figura ficar baixa, aumenta a letra e exporta a
% SVG para ../results/figuras_q2_simples/calibrationsmk.svg. Converter depois
% para PDF (no anfitriao): rsvg-convert -f pdf -o calibrationsmk.pdf calibrationsmk.svg
% Correr a partir da pasta matlab.

origem = fullfile('..', 'simulink', 'L3', 'L03.slx');
pasta = fullfile(pwd, '..', 'results', 'figuras_q2_simples');
if ~exist(pasta, 'dir'), mkdir(pasta); end
tmp = tempname; mkdir(tmp);
nome = 'fig_calibracao';
copyfile(origem, fullfile(tmp, [nome '.slx']));
load_system(fullfile(tmp, [nome '.slx']));

blocos = find_system(nome, 'SearchDepth', 1, 'Type', 'Block');
todos = cell2mat(get_param(blocos, 'Handle'));   % handles nao mudam com o nome
for i = 1:numel(blocos)
    fprintf('%s | %s\n', get_param(blocos{i}, 'BlockType'), ...
        strrep(get_param(blocos{i}, 'Name'), newline, ' '));
end

um = @(varargin) unico(find_system(nome, 'SearchDepth', 1, varargin{:}));
gerador = um('BlockType', 'SignalGenerator');
mux     = um('BlockType', 'Mux');
scope   = um('RegExp', 'on', 'Name', '^Scope$');
pot     = um('RegExp', 'on', 'Name', 'Potentiometer');
gauge   = um('RegExp', 'on', 'Name', 'Gauge');
saida   = um('RegExp', 'on', 'Name', 'Analog\s+Output');

% Posicoes [esquerda cima direita baixo]; entradas do mux em y = 55, 115, 175
set_param(gerador, 'Position', [30 35 80 75]);
set_param(mux,     'Position', [380 20 385 206]);
set_param(saida,   'Position', [130 158 220 192]);
set_param(pot,     'Position', [250 98 340 132]);
set_param(gauge,   'Position', [250 158 340 192]);
set_param(scope,   'Position', [440 95 480 135]);

nomes = {gerador, 'Signal generator'; scope, 'Scope'; saida, 'Motor (D/A)'; ...
         pot, 'Potentiometer'; gauge, 'Strain gage'};
for i = 1:size(nomes, 1)
    h = get_param(nomes{i,1}, 'Handle');
    set_param(h, 'AttributesFormatString', '', 'DropShadow', 'off', ...
        'FontName', 'Arial', 'FontSize', '12')
end
for i = 1:size(nomes, 1)
    h = get_param(nomes{i,1}, 'Handle');
    set_param(h, 'Name', nomes{i,2}, 'ShowName', 'on', 'HideAutomaticName', 'off')
end
set_param(mux, 'ShowName', 'off')

% Refazer as ligacoes e remover os blocos que a figura nao usa (Step, Scope1)
delete_line(find_system(nome, 'FindAll', 'on', 'SearchDepth', 1, 'Type', 'line'));
usados = [gerador, mux, scope, pot, gauge, saida];
arrayfun(@delete_block, setdiff(todos, usados));
porta = @(b) get_param(b, 'PortHandles');
g = porta(gerador); m = porta(mux); s = porta(scope);
p = porta(pot); e = porta(gauge); a = porta(saida);
assert(numel(m.Inport) == 3, 'O mux devia ter 3 entradas.')
ligacoes = [g.Outport(1) m.Inport(1); p.Outport(1) m.Inport(2); ...
            e.Outport(1) m.Inport(3); m.Outport(1) s.Inport(1)];
for i = 1:size(ligacoes, 1)
    add_line(nome, ligacoes(i,1), ligacoes(i,2), 'autorouting', 'on');
end
add_line(nome, [105 55; 105 175; 130 175]);     % ramo para o motor

print(['-s' nome], '-dsvg', fullfile(pasta, 'calibrationsmk.svg'));
close_system(nome, 0);

function b = unico(lista)
assert(numel(lista) == 1, 'Esperado um bloco, encontrados %d.', numel(lista))
b = get_param(lista{1}, 'Handle');
end
