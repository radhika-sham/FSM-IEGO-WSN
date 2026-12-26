function table10_scenario3(nRuns)
%TABLE10_SCENARIO3 FSM-IEGO in Scenario 3, 100-500 nodes, checked at four rounds.
if nargin < 1, nRuns = 30; end
cases = make_cases(3, 100:50:500, {'FSM-IEGO'});
T = run_batch('table10_scenario3', cases, nRuns, [250 500 750 1000]);
save_summary(T, 'table10_scenario3', {'Nodes', 'Checkpoint'}, ...
    {'PDR_pct', 'Throughput_kbps', 'Delay_ms', 'ConsumedPerNode_J', ...
     'ResidualPerNode_J', 'ControlPackets', 'ControlPerDelivered', 'AliveNodes'});
end
