function cfg = config_common()
%CONFIG_COMMON All settings used by every experiment.
%   [P] = value given in the paper.
%   [A] = value NOT given in the paper. It is an assumption of this package.
%         Replace it with the value of the original study where that is known.

% ----- Radio energy model, Eqs. (1)-(4) -----
cfg.Eelec  = 50e-9;        % [P] electronics energy, J/bit
cfg.efs    = 10e-12;       % [P] free-space amplifier, J/bit/m^2
cfg.emp    = 0.0013e-12;   % [P] multipath amplifier, J/bit/m^4
cfg.EDA    = 5e-9;         % [P] data aggregation energy, J/bit
cfg.d0     = sqrt(cfg.efs / cfg.emp);   % [P] Eq. (3)

% ----- Network -----
cfg.commRange    = 30;     % [P] communication range, m (used to screen relay CHs)
cfg.directRange  = Inf;    % [A] longest direct CH-to-BS link, m. Inf = transmit power is adjusted
cfg.ctrlBits     = 200;    % [P] control packet size, bits
cfg.dataRate     = 500e3;  % [P] data rate, bit/s
cfg.roundTime    = 1;      % [P] round duration, s
cfg.chRatio      = 0.05;   % [P] cluster-head ratio, Eq. (6)
cfg.chPeriod     = 1;      % [P] CH selection in every communication round
cfg.linkLossProb = 0;      % [A] random loss of a normal link (no channel loss model in the paper)
cfg.bufferRounds = 5;      % [A] routing window for a buffered packet, rounds

% ----- Eligibility and trust, Eqs. (31)-(33) -----
cfg.energyFrac   = 0.1;    % [P] minimum residual energy as a fraction of E0
cfg.trustInit    = 0.5;    % [P] initial trust
cfg.trustMin     = 0.5;    % [P] minimum trust threshold
cfg.trustWindow  = 50;     % [P] sliding window, forwarding events
cfg.trustMinObs  = 10;     % [P] observations needed before trust is used
cfg.trustEps     = 1e-9;   % [A] small constant of Eqs. (31) and (32)

% ----- Attack model -----
cfg.maliciousRatio = 0.10; % [P] ratio used in Tables 4 and 13
cfg.dropProb       = 0.8;  % [P] drop probability used in Tables 4 and 13
cfg.attackMode     = 'constant';   % 'constant' or 'onoff'
cfg.onRounds       = 10;   % [A] active rounds of the on-off attack
cfg.offRounds      = 10;   % [A] silent rounds of the on-off attack

% ----- Fitness weights, Eqs. (36) and (41) -----
cfg.wFit   = [0.25 0.25 0.25 0.25];   % [P] energy, trust, distance, load
cfg.wRoute = [0.25 0.25 0.25 0.25];   % [P] energy, trust, hop distance, distance to BS

% ----- Optimizer settings (same for all methods) -----
cfg.opt.P       = 10;      % [P] population size
cfg.opt.Tmax    = 100;     % [P] maximum iterations
cfg.opt.maxFE   = 1000;    % [P] fitness evaluations for one optimization
cfg.opt.b       = 1;       % [A] spiral constant b of Eq. (17) and of WOA
cfg.opt.starveLimit = 5;   % [P] updates without improvement before an agent is starved
cfg.opt.starveCoef  = 0.5; % [P] starvation rate control coefficient
cfg.opt.Smax    = 5;       % [P] stagnation iterations before FSM starts
cfg.opt.delta   = 0.25;    % [P] half-width of the FSM interval, Eq. (40)
cfg.opt.fibK    = 8;       % [A] Fibonacci index k of Eqs. (22)-(25), k >= 4

% ----- Runs -----
cfg.seedBase = 1000;       % [P] run r uses seed 1000 + r, that is 1001 to 1030
cfg.untilAllDead = false;  % true in the extended lifetime experiments
cfg.maxRounds    = 10000;  % [A] safety limit for the extended lifetime experiments
end
