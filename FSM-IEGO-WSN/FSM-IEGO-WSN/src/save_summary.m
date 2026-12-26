function S = save_summary(T, name, groups, metrics)
%SAVE_SUMMARY Mean and SD over the runs for each group, saved in results/tables.
S = groupsummary(T, groups, {'mean', 'std'}, metrics);
root = setup_paths();
writetable(S, fullfile(root, 'results', 'tables', [name '.csv']));
disp(S);
end
