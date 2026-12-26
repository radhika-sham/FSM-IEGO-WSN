function table06_statistics(nRuns)
%TABLE06_STATISTICS Statistical analysis over the runs, 100 nodes and 50 rounds.
if nargin < 1, nRuns = 30; end
methods = {'SSA', 'GWO', 'WOA', 'EEFO', 'FSM-IEGO'};
cases = make_cases(1, 100, methods, struct('rounds', 50));
T = run_batch('table06_statistics', cases, nRuns, Inf);
metrics = {'PDR_pct', 'Throughput_kbps', 'Delay_ms', 'Consumed_J', 'Residual_J'};
S = groupsummary(T, 'Algorithm', {'mean', 'std', 'median', @iqr}, metrics);
S.Properties.VariableNames = strrep(S.Properties.VariableNames, 'fun1_', 'iqr_');
root = setup_paths();
writetable(S, fullfile(root, 'results', 'tables', 'table06_statistics.csv'));
disp(S);
compare_methods(T, methods(1:4), metrics, 'table06_statistics_tests');
end
