function nCtrl = setup_clusters(net, heads, isNew)
%SETUP_CLUSTERS Control messages and their energy, Eq. (35).
%   Eq. (35) covers the CH message and its reception by the members. The join
%   reply of each member is an addition of this package [A].
nCtrl = 0;
if ~isNew
    return
end
cfg = net.cfg;
alive = find(net.E > 0);
near = assign_members(net, alive, heads);
rx = radio_rx(cfg, cfg.ctrlBits);
for k = 1:numel(heads)
    c = heads(k);
    m = alive(near == k & alive ~= c);
    if isempty(m)
        reach = 0;
    else
        reach = max(net.D(m, c));
    end
    net.spend(c, radio_tx(cfg, cfg.ctrlBits, reach));          % E_CH_announce
    nCtrl = nCtrl + 1;
    for i = 1:numel(m)
        net.spend(m(i), rx);                                   % E_member_receive
        if net.spend(m(i), radio_tx(cfg, cfg.ctrlBits, net.D(m(i), c)))
            net.spend(c, rx);                                  % join reply [A]
            nCtrl = nCtrl + 1;
        end
    end
end
end
