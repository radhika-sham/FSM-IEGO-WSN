function table04_ablation(nRuns)
%TABLE04_ABLATION EGO, IEGO and FSM-IEGO with 150 nodes, 100 rounds and paired seeds.
if nargin < 1, nRuns = 30; end
methods = {'EGO', 'IEGO', 'FSM-IEGO'};
T = run_batch('table04_ablation', make_cases(1, 150, methods), nRuns, Inf);
metrics = {'PDR_pct', 'Throughput_kbps', 'Delay_ms', 'Consumed_J', 'Residual_J', ...
           'ControlPackets', 'TPR_pct', 'FPR_pct', 'FNR_pct', 'ConvergenceEval', ...
           'SelectTime_ms', 'TotalTime_s'};
save_summary(T, 'table04_ablation', 'Algorithm', metrics);
compare_methods(T, {'EGO', 'IEGO'}, metrics(1:6), 'table04_ablation_tests');
end
