function F = ch_fitness(x, net, T, alive, eligibleIdx, K)
%CH_FITNESS Multi-objective fitness of a candidate, Eqs. (29)-(38). Lower is better.
cfg = net.cfg;
heads = decode_heads(x, eligibleIdx, K);
k = numel(heads);
[near, d] = assign_members(net, alive, heads);

fE = mean(1 - net.E(heads) / cfg.E0);                         % Eq. (29)
fT = mean(1 - T(heads));                                      % Eq. (30)
fD = (mean(d) + mean(net.dBS(heads))) / (2 * cfg.dmax);       % Eq. (37), alive nodes
n  = accumarray(near, 1, [k 1]) - 1;                          % members without the CH
fL = mean(abs(n - mean(n)) / cfg.Ns);                         % Eqs. (34) and (38)

F = cfg.wFit * [fE; fT; fD; fL];                              % Eq. (36)
end
