function table07_attack(nRuns)
%TABLE07_ATTACK Different malicious ratios with constant and on-off packet dropping.
if nargin < 1, nRuns = 30; end
cases = [];
for ratio = [0.10 0.20 0.30]
    for mode = {'constant', 'onoff'}
        c = make_cases(1, 100, {'FSM-IEGO'}, ...
                       struct('maliciousRatio', ratio, 'attackMode', mode{1}));
        cases = [cases, c]; %#ok<AGROW>
    end
end
T = run_batch('table07_attack', cases, nRuns, Inf);
save_summary(T, 'table07_attack', {'MaliciousRatio', 'AttackMode'}, ...
    {'TPR_pct', 'FPR_pct', 'FNR_pct', 'TPR_observed_pct', 'MaliciousObserved', ...
     'PDR_pct', 'Residual_J'});
end
