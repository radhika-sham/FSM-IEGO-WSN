function root = setup_paths()
%SETUP_PATHS Add the package folders to the MATLAB path and create the result folders.
root = fileparts(mfilename('fullpath'));
addpath(root);
sub = {'config', 'src', 'optimizers', 'experiments', 'stats'};
for k = 1:numel(sub)
    addpath(fullfile(root, sub{k}));
end
out = {'results', fullfile('results', 'raw'), fullfile('results', 'tables'), ...
       fullfile('results', 'figures')};
for k = 1:numel(out)
    folder = fullfile(root, out{k});
    if ~exist(folder, 'dir')
        mkdir(folder);
    end
end
end
