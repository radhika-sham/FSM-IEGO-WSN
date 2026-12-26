function T = run_batch(name, cases, nRuns, checkpoints)
%RUN_BATCH Run every case for every seed and save the run-level results.
%   cases        struct array with the fields cfg and algorithm
%   nRuns        number of independent runs
%   checkpoints  rounds at which the metrics are saved (Inf = last round)
%   The file results/raw/<name>_runs.csv has one line for each run and
%   checkpoint. It is rewritten after each case, so finished cases are kept
%   if the program is stopped.
root = setup_paths();
file = fullfile(root, 'results', 'raw', [name '_runs.csv']);
T = table();
for c = 1:numel(cases)
    cfg = cases(c).cfg;
    fprintf('%s: case %d of %d, %s, %d nodes\n', name, c, numel(cases), ...
            cases(c).algorithm, cfg.Ns);
    for r = 1:nRuns
        seed = cfg.seedBase + r;
        out = simulate_network(cfg, cases(c).algorithm, seed);
        for p = checkpoints
            id = table({name}, {cases(c).algorithm}, cfg.scenario, cfg.Ns, ...
                cfg.maliciousRatio, cfg.dropProb, {cfg.attackMode}, r, seed, p, ...
                'VariableNames', {'Experiment', 'Algorithm', 'Scenario', 'Nodes', ...
                'MaliciousRatio', 'DropProb', 'AttackMode', 'Run', 'Seed', 'Checkpoint'});
            T = [T; id, metrics_at_round(out, cfg, p)]; %#ok<AGROW>
        end
    end
    writetable(T, file);
end
end
