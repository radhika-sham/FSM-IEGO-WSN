classdef NetworkState < handle
    %NETWORKSTATE Nodes, residual energy and the trust windows of one simulation run.
    %   The paper defines the trust T_ij for observer i and node j. The CH
    %   selection needs one value for each node. So the events seen by all
    %   observers of node j are kept in one window of node j [A].
    properties
        cfg
        pos            % Ns x 2 node positions, m
        D              % Ns x Ns node distances, m
        dBS            % Ns x 1 distance to the base station, m
        E              % Ns x 1 residual energy, J
        malicious      % Ns x 1 logical
        win            % W x Ns events: 1 forwarded, -1 failed, 0 empty
        ptr            % 1 x Ns next write position in each window
        attackStream   % random stream for packet drops and link losses
    end
    methods
        function s = NetworkState(cfg, seed)
            % The deployment and the attack have their own streams. So all
            % methods get the same nodes and attackers for the same seed.
            place = RandStream('mt19937ar', 'Seed', seed);
            s.attackStream = RandStream('mt19937ar', 'Seed', seed + 100000);
            N = cfg.Ns;
            s.cfg = cfg;
            s.pos = rand(place, N, 2) .* cfg.area;
            dx = s.pos(:,1) - s.pos(:,1)';
            dy = s.pos(:,2) - s.pos(:,2)';
            s.D   = sqrt(dx.^2 + dy.^2);
            s.dBS = sqrt(sum((s.pos - cfg.bs).^2, 2));
            s.E   = cfg.E0 * ones(N, 1);
            s.malicious = false(N, 1);
            order = randperm(place, N);
            s.malicious(order(1:round(cfg.maliciousRatio * N))) = true;
            s.win = zeros(cfg.trustWindow, N);
            s.ptr = ones(1, N);
        end
        function ok = spend(s, j, e)
            %SPEND Take energy e from node j. ok is false when the node cannot pay.
            ok = s.E(j) > 0 && s.E(j) >= e;
            s.E(j) = max(0, s.E(j) - e);
        end
        function addEvents(s, j, forwarded)
            %ADDEVENTS Add forwarding events of node j to its sliding window.
            W = s.cfg.trustWindow;
            for k = 1:numel(forwarded)
                s.win(s.ptr(j), j) = 2 * double(forwarded(k)) - 1;
                s.ptr(j) = mod(s.ptr(j), W) + 1;
            end
        end
        function [T, nObs] = trust(s)
            %TRUST Direct trust of every node, Eqs. (31) and (32).
            S = sum(s.win == 1, 1)';
            F = sum(s.win == -1, 1)';
            nObs = S + F;
            T = S ./ (S + F + s.cfg.trustEps);
            T(nObs < s.cfg.trustMinObs) = s.cfg.trustInit;
        end
        function ok = eligible(s, T)
            %ELIGIBLE Energy and trust screening of CHs and relays, Eq. (33).
            ok = s.E > 0 & s.E >= s.cfg.energyFrac * s.cfg.E0 & T >= s.cfg.trustMin;
        end
    end
end
