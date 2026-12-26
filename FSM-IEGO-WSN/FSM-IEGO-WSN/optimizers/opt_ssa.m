function opt_ssa(ev, dim, opt)
%OPT_SSA Salp Swarm Algorithm (Mirjalili et al., 2017), bounds [0,1].
%   The first half of the chain are leaders, as in the published MATLAB code.
P = opt.P;
X = rand(P, dim);
ev.evalAll(X);
ev.mark();
for t = 2:opt.Tmax
    if ev.left() <= 0
        break
    end
    food = ev.bestX;
    c1 = 2 * exp(-(4 * t / opt.Tmax)^2);
    for i = 1:P
        if i <= P/2
            c2 = rand(1, dim);
            side = 2 * (rand(1, dim) >= 0.5) - 1;
            X(i,:) = food + side .* (c1 * c2);
        else
            X(i,:) = (X(i,:) + X(i-1,:)) / 2;
        end
    end
    X = clip01(X);
    ev.evalAll(X);
    ev.mark();
end
end
