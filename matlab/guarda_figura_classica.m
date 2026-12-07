function guarda_figura_classica(fig, nome)
% Legenda como na Fig. 5: texto preto, contorno fino cinzento, amostra curta
lg = findobj(fig, 'Type', 'legend');
for k = 1:numel(lg)
    set(lg(k), 'TextColor', 'k', 'EdgeColor', [0.15 0.15 0.15], 'Color', 'w', 'LineWidth', 0.25)
    lg(k).ItemTokenSize = [12 18];
end
exportgraphics(fig, [nome '.png'], 'Resolution', 600, 'Padding', 'figure')
close(fig)
end
