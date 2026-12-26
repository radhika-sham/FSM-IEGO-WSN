function [path, status] = find_route(net, src, heads, T)
%FIND_ROUTE Greedy trust-aware next-hop route from a CH to the base station.
%   status is 'bs' when the route reaches the BS and 'none' when it does not.
%   path lists the relay CHs after src. The last hop goes to the BS.
cfg = net.cfg;
ok = net.eligible(T);
path = [];
cur = src;
while true
    if net.dBS(cur) <= cfg.commRange
        status = 'bs';                          % BS is inside the range
        return
    end
    c = heads(heads ~= cur);
    c = c(ok(c) & net.D(c, cur) <= cfg.commRange & net.dBS(c) < net.dBS(cur));
    if isempty(c)
        break
    end
    w = cfg.wRoute;                             % Eq. (41)
    f = w(1) * (1 - net.E(c) / cfg.E0) + w(2) * (1 - T(c)) ...
      + w(3) * net.D(c, cur) / cfg.dmax + w(4) * net.dBS(c) / cfg.dmax;
    [~, best] = min(f);
    cur = c(best);
    path(end+1) = cur; %#ok<AGROW>
end
% No eligible relay: direct transmission when it is feasible.
need = radio_tx(cfg, cfg.packetBits, net.dBS(cur));
if net.dBS(cur) <= cfg.directRange && net.E(cur) >= need
    status = 'bs';
else
    status = 'none';
end
end
