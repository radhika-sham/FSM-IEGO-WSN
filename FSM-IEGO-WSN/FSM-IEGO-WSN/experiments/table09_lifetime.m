function table09_lifetime(nRuns)
%TABLE09_LIFETIME Lifetime of FSM-IEGO with 100 and 200 nodes in Scenario 1.
%   The run goes on until all nodes are dead or cfg.maxRounds is reached.
if nargin < 1, nRuns = 30; end
cases = make_cases(1, [100 200], {'FSM-IEGO'}, struct('untilAllDead', true));
T = run_batch('table09_lifetime', cases, nRuns, [100 Inf]);
save_summary(T, 'table09_lifetime', {'Nodes', 'Checkpoint'}, ...
    {'FirstNodeDead_round', 'HalfNodesDead_round', 'LastNodeDead_round', ...
     'ConsumedPerNode_J', 'PDR_pct', 'Throughput_kbps', 'Delay_ms'});
end
