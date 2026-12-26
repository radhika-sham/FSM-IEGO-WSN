function opt_gwo(ev, dim, opt)
%OPT_GWO Grey Wolf Optimizer (Mirjalili et al., 2014), bounds [0,1].
P = opt.P;
X = rand(P, dim);
leadX = zeros(3, dim);           % alpha, beta and delta wolves
leadF = inf(3, 1);
f = ev.evalAll(X);
[leadX, leadF] = update_leaders(leadX, leadF, X, f);
ev.mark();
for t = 2:opt.Tmax
    if ev.left() <= 0
        break
    end
    a = 2 - 2 * (t / opt.Tmax);
    for i = 1:P
        total = zeros(1, dim);
        for w = 1:3
            A = 2 * a * rand(1, dim) - a;
            C = 2 * rand(1, dim);
            total = total + leadX(w,:) - A .* abs(C .* leadX(w,:) - X(i,:));
        end
        X(i,:) = total / 3;
    end
    X = clip01(X);
    f = ev.evalAll(X);
    [leadX, leadF] = update_leaders(leadX, leadF, X, f);
    ev.mark();
end
end

function [leadX, leadF] = update_leaders(leadX, leadF, X, f)
allX = [leadX; X];
[allF, order] = sort([leadF; f]);
leadF = allF(1:3);
leadX = allX(order(1:3), :);
end
