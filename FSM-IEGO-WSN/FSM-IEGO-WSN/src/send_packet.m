function [delivered, hops] = send_packet(net, src, path, attackOn)
%SEND_PACKET Send one aggregated packet along the relay path to the BS.
%   A malicious relay drops the whole aggregated packet with the drop probability.
%   The sender records one forwarding event for each relay.
cfg = net.cfg;
delivered = false;
hops = 0;
cur = src;
for h = 1:numel(path)
    nxt = path(h);
    if ~net.spend(cur, radio_tx(cfg, cfg.packetBits, net.D(cur, nxt)))
        return
    end
    if ~net.spend(nxt, radio_rx(cfg, cfg.packetBits))
        return
    end
    hops = hops + 1;
    lost = rand(net.attackStream) < cfg.linkLossProb;
    draw = rand(net.attackStream) < cfg.dropProb;
    dropped = attackOn && net.malicious(nxt) && draw;
    net.addEvents(nxt, ~lost && ~dropped);
    if lost || dropped
        return
    end
    cur = nxt;
end
if ~net.spend(cur, radio_tx(cfg, cfg.packetBits, net.dBS(cur)))
    return
end
hops = hops + 1;
delivered = rand(net.attackStream) >= cfg.linkLossProb;
end
