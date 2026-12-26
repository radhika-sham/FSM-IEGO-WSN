function table12_scenario1(nRuns)
%TABLE12_SCENARIO1 FSM-IEGO in Scenario 1 until all nodes are dead, 100-500 nodes.
if nargin < 1, nRuns = 30; end
cases = make_cases(1, 100:100:500, {'FSM-IEGO'}, struct('untilAllDead', true));
T = run_batch('table12_scenario1', cases, nRuns, [100 Inf]);
save_summary(T, 'table12_scenario1', {'Nodes', 'Checkpoint'}, ...
    {'FirstNodeDead_round', 'HalfNodesDead_round', 'LastNodeDead_round', ...
     'ConsumedPerNode_J', 'PDR_pct', 'Throughput_kbps', 'Delay_ms'});
end
