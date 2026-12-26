function table13_methods(nRuns)
%TABLE13_METHODS Five methods with 50, 100 and 150 nodes. Also draws Figs. 4-8.
if nargin < 1, nRuns = 30; end
methods = {'SSA', 'GWO', 'WOA', 'EEFO', 'FSM-IEGO'};
nodes = [50 100 150];
T = run_batch('table13_methods', make_cases(1, nodes, methods), nRuns, Inf);
metrics = {'PDR_pct', 'Throughput_kbps', 'Delay_ms', 'Consumed_J', 'Residual_J'};
save_summary(T, 'table13_methods', {'Nodes', 'Algorithm'}, metrics);
plot_methods(T, nodes, methods);
end
