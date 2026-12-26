function main_run_all(nRuns)
%MAIN_RUN_ALL Run all experiments one after the other.
%   main_run_all        30 runs, as in the paper
%   main_run_all(2)     short trial with 2 runs
%   The complete work takes long. The scripts in experiments/ can also be
%   started one at a time.
if nargin < 1, nRuns = 30; end
setup_paths();
table04_ablation(nRuns);
table05_runtime(nRuns);
table06_statistics(nRuns);
table07_attack(nRuns);
table09_lifetime(nRuns);
table10_scenario3(nRuns);
table11_scenario2(nRuns);
table12_scenario1(nRuns);
table13_methods(nRuns);
fig09_convergence(nRuns);
fprintf('Finished. See the folder results.\n');
end
