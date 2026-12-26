function cfg = config_scenario(id, nNodes)
%CONFIG_SCENARIO Common settings plus one of the three scenarios of Table 8.
cfg = config_common();
cfg.scenario = id;
cfg.Ns = nNodes;
switch id
    case 1
        cfg.area = [100 100];  cfg.E0 = 0.5;  cfg.packetBits = 4000;   % [P]
        cfg.rounds = 100;                                              % [P]
    case 2
        cfg.area = [100 100];  cfg.E0 = 0.3;  cfg.packetBits = 512*8;  % [P]
        cfg.rounds = 50;                                               % [P]
    case 3
        cfg.area = [1000 1000]; cfg.E0 = 1.0; cfg.packetBits = 500*8;  % [P]
        cfg.rounds = 1000;  % [P] values at 250, 500, 750 and 1000 rounds are saved
    otherwise
        error('config_scenario:id', 'Scenario must be 1, 2 or 3.');
end
cfg.bs   = cfg.area / 2;    % [P] (50,50) m for the ablation; [A] area centre for the others
cfg.dmax = hypot(cfg.area(1), cfg.area(2));   % [P] diagonal of the sensing area
end
