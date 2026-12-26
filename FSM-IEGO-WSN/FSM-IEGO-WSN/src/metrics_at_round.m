function row = metrics_at_round(out, cfg, r)
%METRICS_AT_ROUND Metrics of Eqs. (42)-(50) after r rounds, as a one-row table.
h = out.hist;
r = min(r, out.rounds);
E0 = cfg.Ns * cfg.E0;
got = h.received(r);

row = table();
row.Rounds            = r;
row.PDR_pct           = 100 * got / h.sent(r);                              % Eq. (44)
row.PLR_pct           = 100 * (h.sent(r) - got) / h.sent(r);                % Eq. (45)
row.Throughput_kbps   = got * cfg.packetBits / (r * cfg.roundTime) / 1000;  % Eq. (46)
row.Delay_ms          = 1000 * h.delaySum(r) / max(got, 1);                 % Eq. (47)
row.Residual_J        = h.residual(r);                                      % Eq. (42)
row.Consumed_J        = E0 - h.residual(r);                                 % Eq. (43)
row.ConsumedPerNode_J = row.Consumed_J / cfg.Ns;
row.ResidualPerNode_J = row.Residual_J / cfg.Ns;
row.AliveNodes        = h.alive(r);                                         % Eq. (49)
row.DeadNodes         = cfg.Ns - h.alive(r);                                % Eq. (50)
row.ControlPackets    = h.control(r);
row.ControlPerDelivered = h.control(r) / max(got, 1);

% Lifetime, Eq. (48). NaN when the event did not occur within the run.
row.FirstNodeDead_round = first_round(h.alive < cfg.Ns);
row.HalfNodesDead_round = first_round(h.alive <= cfg.Ns / 2);
row.LastNodeDead_round  = first_round(h.alive == 0);

% Detection of malicious nodes at the end of the run.
bad = out.malicious;
row.TPR_pct = 100 * sum(out.detected & bad)  / max(sum(bad), 1);
row.FPR_pct = 100 * sum(out.detected & ~bad) / max(sum(~bad), 1);
row.FNR_pct = 100 * sum(~out.detected & bad) / max(sum(bad), 1);
seen = bad & out.observed;       % malicious nodes with at least 10 observations
row.MaliciousObserved = sum(seen);
row.TPR_observed_pct  = 100 * sum(out.detected & seen) / max(sum(seen), 1);
if ~any(seen)
    row.TPR_observed_pct = NaN;
end

% Cost and convergence.
row.SelectTime_ms = 1000 * mean(h.tSelect(1:r));
row.RouteTime_ms  = 1000 * mean(h.tRoute(1:r));
row.TotalTime_s   = out.totalTime;
row.ConvergenceEval = out.first.convEval;
row.ConvergenceIter = out.first.convIter;
end

function r = first_round(flag)
r = find(flag, 1);
if isempty(r)
    r = NaN;
end
end
