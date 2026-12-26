function table11_scenario2(nRuns)
%TABLE11_SCENARIO2 FSM-IEGO in Scenario 2 with 50, 100, 150 and 200 nodes.
if nargin < 1, nRuns = 30; end
T = run_batch('table11_scenario2', make_cases(2, [50 100 150 200], {'FSM-IEGO'}), nRuns, Inf);
save_summary(T, 'table11_scenario2', 'Nodes', ...
    {'PDR_pct', 'PLR_pct', 'Throughput_kbps', 'Delay_ms', 'Consumed_J', 'Residual_J'});
end
