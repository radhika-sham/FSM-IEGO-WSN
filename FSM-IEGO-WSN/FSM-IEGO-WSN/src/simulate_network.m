function out = simulate_network(cfg, algorithm, seed)
%SIMULATE_NETWORK One full simulation run, following Algorithm 1 and Fig. 3.
%   out.hist holds the cumulative values after each round. metrics_at_round
%   converts them to the metrics of Eqs. (42)-(50).
net = NetworkState(cfg, seed);
rng(seed + 200000, 'twister');          % stream of the optimization method
Ns = cfg.Ns;
if cfg.untilAllDead
    R = cfg.maxRounds;
else
    R = cfg.rounds;
end
z = zeros(R, 1);
h = struct('sent', z, 'received', z, 'delaySum', z, 'control', z, ...
           'residual', z, 'alive', z, 'tSelect', z, 'tRoute', z);
sent = 0;  received = 0;  delaySum = 0;  control = 0;
heads = [];
buffer = zeros(0, 4);   % [CH, packets, members among them, round]
first = [];
hopTime = cfg.packetBits / cfg.dataRate;     % transmission delay of one hop, s [A]
startTime = tic;

for r = 1:R
    attackOn = attack_is_on(cfg, r);

    % ----- Cluster-head selection and cluster maintenance -----
    t0 = tic;
    isNew = mod(r - 1, cfg.chPeriod) == 0 || needs_maintenance(net, heads);
    if isNew
        [heads, info] = select_heads(net, algorithm);
        if r == 1
            first = info;
        end
    end
    h.tSelect(r) = toc(t0);
    if ~isempty(heads)
        control = control + setup_clusters(net, heads, isNew);
    end

    % ----- Buffered packets get a new chance -----
    [buffer, n, d] = retry_buffer(net, buffer, heads, r, attackOn, hopTime);
    received = received + n;
    delaySum = delaySum + d;

    alive = find(net.E > 0);
    sent = sent + numel(alive);              % one packet for each alive node

    if isempty(heads)
        % No node passes the screening: alive nodes send directly to the BS [A].
        for i = alive'
            if net.dBS(i) <= cfg.directRange && ...
                    net.spend(i, radio_tx(cfg, cfg.packetBits, net.dBS(i))) && ...
                    rand(net.attackStream) >= cfg.linkLossProb
                received = received + 1;
                delaySum = delaySum + hopTime;
            end
        end
    else
        near = assign_members(net, alive, heads);
        for k = 1:numel(heads)
            c = heads(k);
            if net.E(c) <= 0
                continue
            end
            members = alive(near == k & alive ~= c);
            nMembers = collect_members(net, c, members, attackOn);
            if net.E(c) <= 0
                continue
            end
            net.spend(c, (nMembers + 1) * cfg.packetBits * cfg.EDA);     % Eq. (4)

            t0 = tic;
            [path, status] = find_route(net, c, heads, net.trust());
            h.tRoute(r) = h.tRoute(r) + toc(t0);
            if strcmp(status, 'none')
                buffer(end+1, :) = [c, nMembers + 1, nMembers, r]; %#ok<AGROW>
                continue
            end
            control = control + route_messages(net, c, path);
            [ok, hops] = send_packet(net, c, path, attackOn);
            if ok
                received = received + nMembers + 1;
                delaySum = delaySum + hopTime * (hops * (nMembers + 1) + nMembers);
            end
        end
    end

    h.sent(r) = sent;          h.received(r) = received;
    h.delaySum(r) = delaySum;  h.control(r) = control;
    h.residual(r) = sum(net.E);                                          % Eq. (42)
    h.alive(r) = sum(net.E > 0);                                         % Eq. (49)
    if h.alive(r) == 0
        break
    end
end

names = fieldnames(h);
for k = 1:numel(names)
    h.(names{k}) = h.(names{k})(1:r);
end
out.hist = h;
out.rounds = r;
out.totalTime = toc(startTime);
out.first = first;
[T, nObs] = net.trust();
out.detected  = nObs >= cfg.trustMinObs & T < cfg.trustMin;
out.observed  = nObs >= cfg.trustMinObs;
out.malicious = net.malicious;
end

% ======================================================================
function on = attack_is_on(cfg, r)
switch cfg.attackMode
    case 'constant'
        on = true;
    case 'onoff'
        on = mod(r - 1, cfg.onRounds + cfg.offRounds) < cfg.onRounds;
    otherwise
        error('simulate_network:attack', 'Unknown attack mode: %s', cfg.attackMode);
end
end

function yes = needs_maintenance(net, heads)
%NEEDS_MAINTENANCE Triggers of Section 3.5: CH energy, CH trust or loss of route.
if isempty(heads)
    yes = true;
    return
end
T = net.trust();
ok = net.eligible(T);
yes = any(~ok(heads));
for k = 1:numel(heads)
    if yes
        return
    end
    [~, status] = find_route(net, heads(k), heads, T);
    yes = strcmp(status, 'none');
end
end

function n = collect_members(net, c, members, attackOn)
%COLLECT_MEMBERS Member packets that reach CH c and are kept for forwarding.
%   A malicious CH drops each member packet with the drop probability.
cfg = net.cfg;
n = 0;
for i = 1:numel(members)
    m = members(i);
    if ~net.spend(m, radio_tx(cfg, cfg.packetBits, net.D(m, c)))
        continue
    end
    if ~net.spend(c, radio_rx(cfg, cfg.packetBits))
        return
    end
    lost = rand(net.attackStream) < cfg.linkLossProb;
    draw = rand(net.attackStream) < cfg.dropProb;
    dropped = attackOn && net.malicious(c) && draw;
    net.addEvents(c, ~lost && ~dropped);
    n = n + double(~lost && ~dropped);
end
end

function n = route_messages(net, c, path)
%ROUTE_MESSAGES One control message for each hop of the route [A].
cfg = net.cfg;
n = 0;
cur = c;
for h = 1:numel(path)
    net.spend(cur, radio_tx(cfg, cfg.ctrlBits, net.D(cur, path(h))));
    net.spend(path(h), radio_rx(cfg, cfg.ctrlBits));
    n = n + 1;
    cur = path(h);
end
net.spend(cur, radio_tx(cfg, cfg.ctrlBits, net.dBS(cur)));
n = n + 1;
end

function [buffer, received, delaySum] = retry_buffer(net, buffer, heads, r, attackOn, hopTime)
%RETRY_BUFFER Try the buffered packets again. Old packets are dropped and counted as lost.
received = 0;
delaySum = 0;
cfg = net.cfg;
keep = true(size(buffer, 1), 1);
T = net.trust();
for k = 1:size(buffer, 1)
    c = buffer(k, 1);
    waited = r - buffer(k, 4);
    if net.E(c) <= 0 || waited > cfg.bufferRounds
        keep(k) = false;                       % the routing window is over
        continue
    end
    [path, status] = find_route(net, c, heads, T);
    if strcmp(status, 'none')
        continue
    end
    keep(k) = false;
    [ok, hops] = send_packet(net, c, path, attackOn);
    if ok
        nAll = buffer(k, 2);
        received = received + nAll;
        delaySum = delaySum + nAll * (waited * cfg.roundTime + hops * hopTime) ...
                 + buffer(k, 3) * hopTime;
    end
end
buffer = buffer(keep, :);
end
