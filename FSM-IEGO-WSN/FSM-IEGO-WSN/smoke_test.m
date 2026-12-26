function smoke_test()
%SMOKE_TEST Short first check of the installation. Its numbers are not results.
%   Each method runs 3 rounds on 30 nodes, and simple balance checks are made.
setup_paths();
methods = {'SSA', 'GWO', 'WOA', 'EEFO', 'EGO', 'IEGO', 'FSM-IEGO'};
for scenario = 1:3
    for a = 1:numel(methods)
        cfg = config_scenario(scenario, 30);
        cfg.rounds = 3;
        out  = simulate_network(cfg, methods{a}, 1);
        again = simulate_network(cfg, methods{a}, 1);
        row = metrics_at_round(out, cfg, Inf);
        assert(row.PDR_pct >= 0 && row.PDR_pct <= 100, 'PDR out of range');
        assert(abs(row.PDR_pct + row.PLR_pct - 100) < 1e-9, 'PDR and PLR do not add to 100');
        assert(row.Consumed_J > 0 && row.Residual_J >= 0, 'Energy balance is wrong');
        assert(all(diff(out.hist.residual) <= 1e-12), 'Residual energy has increased');
        assert(isequal(out.hist.received, again.hist.received), 'Same seed gave two results');
        assert(all(diff(out.first.curveFE(~isnan(out.first.curveFE))) <= 0), 'Best fitness became worse');
        fprintf('Scenario %d, %-8s passed\n', scenario, methods{a});
    end
end
% Holm correction on an example that can be checked by hand.
assert(max(abs(holm_correction([0.01 0.04 0.03]) - [0.03 0.06 0.06])) < 1e-12);
fprintf('All checks passed.\n');
end
