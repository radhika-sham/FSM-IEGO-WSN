function plot_methods(T, nodes, methods)
%PLOT_METHODS Bar charts of the five metrics of Table 13 (Figs. 4-8 of the paper).
root = setup_paths();
metrics = {'PDR_pct', 'Throughput_kbps', 'Delay_ms', 'Consumed_J', 'Residual_J'};
labels  = {'Packet delivery ratio (%)', 'Throughput (kbps)', 'End-to-end delay (ms)', ...
           'Energy consumption (J)', 'Residual energy (J)'};
files   = {'pdr', 'throughput', 'delay', 'energy_consumption', 'residual_energy'};
for m = 1:numel(metrics)
    avg = zeros(numel(nodes), numel(methods));
    for i = 1:numel(nodes)
        for a = 1:numel(methods)
            pick = T.Nodes == nodes(i) & strcmp(T.Algorithm, methods{a});
            avg(i, a) = mean(T.(metrics{m})(pick));
        end
    end
    f = figure('Visible', 'off', 'Color', 'w');
    bar(avg);
    set(gca, 'XTickLabel', compose('%d', nodes));
    xlabel('Number of nodes');
    ylabel(labels{m});
    legend(methods, 'Location', 'bestoutside');
    grid on;
    exportgraphics(f, fullfile(root, 'results', 'figures', ...
        ['method_comparison_' files{m} '.png']), 'Resolution', 600);
    close(f);
end
end
