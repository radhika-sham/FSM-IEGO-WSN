function opt_ego(ev, dim, opt, useStarvation, useFSM)
%OPT_EGO EGO, IEGO and FSM-IEGO in one function, so the ablation changes only the switches.
%   EGO       useStarvation = false, useFSM = false
%   IEGO      useStarvation = true,  useFSM = false
%   FSM-IEGO  useStarvation = true,  useFSM = true
%
%   Points that the paper leaves open and this code fixes [A]:
%   - One evaluation for each agent in one iteration, as P x Tmax = 1000 is the budget.
%     The agent explores with Eq. (7) when |2a*rand - a| >= 1, otherwise it
%     exploits with Eqs. (15)-(20).
%   - XG is the best position of the agent itself (Eq. (8) has the index i) and
%     XP, the prey, is the best position of the whole population.
%   - XE is a random agent when Eq. (15) does not apply.
P = opt.P;
X  = rand(P, dim);
XG = X;
fG = ev.evalAll(X);
ev.mark();                       % iteration 1 is the initial population
idle  = zeros(P, 1);             % updates without improvement of each agent
stall = 0;                       % S of Eq. (39)

for t = 2:opt.Tmax
    if ev.left() <= 0
        break
    end
    oldBest = ev.bestF;
    a = 2 - 2 * (t / opt.Tmax);                            % Eq. (11)
    starvationRate = 100 * (t / opt.Tmax);                 % Eq. (16)

    for i = 1:P
        if ev.left() <= 0
            break
        end
        if useStarvation && idle(i) >= opt.starveLimit
            xNew = starvation_move(X, ev.bestX, opt);
            idle(i) = 0;
        else
            C1 = 2 * a * rand(1, dim) - a;                 % Eq. (9)
            C2 = 2 * rand(1, dim);                         % Eq. (10)
            if abs(2 * a * rand - a) >= 1
                Xr = X(randi(P), :);
                xNew = Xr + C1 .* abs(X(i,:) - C2 .* Xr);  % Eq. (7)
            else
                XP = ev.bestX;
                r3 = (a - 2) * rand + 2;                   % Eq. (13)
                r4 = 100 * rand;                           % Eq. (14)
                if r4 <= starvationRate
                    XE = C2 .* XG(i,:);                    % Eq. (15)
                else
                    XE = X(randi(P), :);
                end
                X1 = exp(opt.b * r3) * sin(2*pi*r3) * C1 .* abs(XE - XP) + XE;   % Eq. (17)
                X2 = XG(i,:) + C1 .* abs(XG(i,:) - XP);                          % Eq. (18)
                if rand < 0.5
                    xNew = (0.8 * X1 + 0.2 * X2) / 2;      % Eq. (19)
                else
                    xNew = (0.2 * X1 + 0.8 * X2) / 2;      % Eq. (20)
                end
            end
        end
        X(i,:) = clip01(xNew);
        f = ev.eval(X(i,:));
        if f < fG(i)                                       % Eq. (8)
            fG(i) = f;
            XG(i,:) = X(i,:);
            idle(i) = 0;
        else
            idle(i) = idle(i) + 1;
        end
    end

    if ev.bestF < oldBest                                  % Eq. (39)
        stall = 0;
    else
        stall = stall + 1;
    end
    if useFSM && stall >= opt.Smax && ev.left() >= opt.fibK
        fibonacci_search(ev, dim, opt);
        stall = 0;
    end
    ev.mark();
end
end

function x = starvation_move(X, xBest, opt)
%STARVATION_MOVE Three-agent average or shifting move for a starved agent.
r = randperm(size(X, 1), 3);
if rand < opt.starveCoef
    x = (X(r(1),:) + X(r(2),:) + X(r(3),:)) / 3;
else
    lambda = 2 * rand(1, size(X, 2)) - 1;
    x = xBest + lambda .* (X(r(1),:) - X(r(2),:));
end
end
