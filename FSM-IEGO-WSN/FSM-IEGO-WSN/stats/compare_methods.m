function S = compare_methods(T, baselines, metrics, name)
%COMPARE_METHODS Paired tests of each baseline against FSM-IEGO, for all metrics.
%   Holm correction is applied over all the tests of the table.
rows = {};
for m = 1:numel(metrics)
    prop = metric_by_seed(T, 'FSM-IEGO', metrics{m});
    for b = 1:numel(baselines)
        s = paired_stats(metric_by_seed(T, baselines{b}, metrics{m}), prop);
        rows(end+1, :) = [{metrics{m}, baselines{b}}, struct2cell(s)']; %#ok<AGROW>
    end
end
S = cell2table(rows, 'VariableNames', [{'Metric', 'Baseline'}, fieldnames(s)']);
S.p_holm = holm_correction(S.p_wilcoxon);
root = setup_paths();
writetable(S, fullfile(root, 'results', 'tables', [name '.csv']));
disp(S);
end

function x = metric_by_seed(T, algorithm, metric)
%METRIC_BY_SEED Values in the order of the seeds, so the pairs are right.
part = sortrows(T(strcmp(T.Algorithm, algorithm), :), 'Seed');
x = part.(metric);
end
