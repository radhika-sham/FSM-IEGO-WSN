function fig09_convergence(nRuns)
%FIG09_CONVERGENCE First-round convergence of EGO, IEGO and FSM-IEGO, 150 nodes.
if nargin < 1, nRuns = 30; end
root = setup_paths();
methods = {'EGO', 'IEGO', 'FSM-IEGO'};
cfg = config_scenario(1, 150);
curve = zeros(nRuns, cfg.opt.maxFE, numel(methods));
for a = 1:numel(methods)
    for r = 1:nRuns
        seed = cfg.seedBase + r;
        net = NetworkState(cfg, seed);
        rng(seed + 200000, 'twister');
        [~, info] = select_heads(net, methods{a});
        curve(r, :, a) = info.curveFE;
    end
end
avg = squeeze(mean(curve, 1));
S = array2table([(1:cfg.opt.maxFE)', avg], ...
    'VariableNames', {'Evaluation', 'EGO', 'IEGO', 'FSM_IEGO'});
writetable(S, fullfile(root, 'results', 'tables', 'fig09_convergence.csv'));

f = figure('Visible', 'off', 'Color', 'w');
plot(avg, 'LineWidth', 1.5);
xlabel('Fitness evaluations');
ylabel('Mean best fitness');
legend(methods, 'Location', 'northeast');
grid on;
exportgraphics(f, fullfile(root, 'results', 'figures', 'fig09_convergence.png'), 'Resolution', 600);
close(f);
end
