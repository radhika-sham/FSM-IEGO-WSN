function table05_runtime(nRuns)
%TABLE05_RUNTIME Execution time of the optimization methods with 100 nodes.
%   Times depend on the computer. Keep other programs closed while it runs.
if nargin < 1, nRuns = 30; end
methods = {'SSA', 'GWO', 'WOA', 'EEFO', 'FSM-IEGO'};
T = run_batch('table05_runtime', make_cases(1, 100, methods), nRuns, Inf);
save_summary(T, 'table05_runtime', 'Algorithm', ...
             {'SelectTime_ms', 'RouteTime_ms', 'TotalTime_s', 'ConvergenceIter'});
end
