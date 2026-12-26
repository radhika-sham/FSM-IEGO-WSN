function cases = make_cases(scenario, nodes, algorithms, changes)
%MAKE_CASES Case list for run_batch: all node counts with all algorithms.
%   changes is a struct whose fields replace the fields of the configuration.
if nargin < 4
    changes = struct();
end
cases = struct('cfg', {}, 'algorithm', {});
names = fieldnames(changes);
for n = nodes
    for a = 1:numel(algorithms)
        cfg = config_scenario(scenario, n);
        for k = 1:numel(names)
            cfg.(names{k}) = changes.(names{k});
        end
        cases(end+1) = struct('cfg', cfg, 'algorithm', algorithms{a}); %#ok<AGROW>
    end
end
end
