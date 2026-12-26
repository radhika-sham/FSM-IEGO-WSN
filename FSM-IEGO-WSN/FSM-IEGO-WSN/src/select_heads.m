function [heads, info] = select_heads(net, algorithm)
%SELECT_HEADS One cluster-head optimization with the given algorithm.
%   heads is empty when no node passes the energy and trust screening.
cfg = net.cfg;
info = struct('curveIt', [], 'curveFE', [], 'convEval', NaN, 'convIter', NaN, 'bestF', NaN);
T = net.trust();
alive = find(net.E > 0);
eligibleIdx = find(net.eligible(T));
if isempty(eligibleIdx)
    heads = [];
    return
end
K  = max(1, ceil(cfg.chRatio * cfg.Ns - 1e-9));                     % Eq. (6)
ev = Evaluator(@(x) ch_fitness(x, net, T, alive, eligibleIdx, K), cfg.opt);
run_optimizer(algorithm, ev, cfg.Ns, cfg.opt);
heads = decode_heads(ev.bestX, eligibleIdx, K);

info.bestF   = ev.bestF;
info.curveIt = ev.iterationCurve();
info.curveFE = ev.curveFE;
limit = ev.bestF + 0.01 * abs(ev.bestF);       % within 1% of the final fitness
info.convEval = find(ev.curveFE(1:ev.n) <= limit, 1);
info.convIter = find(info.curveIt <= limit, 1);
end
