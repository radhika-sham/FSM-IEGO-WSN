function opt_woa(ev, dim, opt)
%OPT_WOA Whale Optimization Algorithm (Mirjalili and Lewis, 2016), bounds [0,1].
P = opt.P;
X = rand(P, dim);
ev.evalAll(X);
ev.mark();
for t = 2:opt.Tmax
    if ev.left() <= 0
        break
    end
    best = ev.bestX;
    a  = 2 - 2 * (t / opt.Tmax);
    a2 = -1 - t / opt.Tmax;
    for i = 1:P
        A = 2 * a * rand - a;
        C = 2 * rand;
        if rand < 0.5
            if abs(A) >= 1
                ref = X(randi(P), :);
            else
                ref = best;
            end
            X(i,:) = ref - A * abs(C * ref - X(i,:));
        else
            l = (a2 - 1) * rand + 1;
            X(i,:) = abs(best - X(i,:)) * exp(opt.b * l) * cos(2*pi*l) + best;
        end
    end
    X = clip01(X);
    ev.evalAll(X);
    ev.mark();
end
end
