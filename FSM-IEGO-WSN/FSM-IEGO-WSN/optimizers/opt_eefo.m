function opt_eefo(ev, dim, opt)
%OPT_EEFO Electric Eel Foraging Optimization (Zhao et al., 2024), bounds [0,1].
%   Interacting, resting, hunting and migrating moves with greedy selection.
P = opt.P;
T = opt.Tmax;
X = rand(P, dim);
f = ev.evalAll(X);
ev.mark();
for t = 2:T
    if ev.left() <= 0
        break
    end
    E0 = 4 * (1 - t / T);
    for i = 1:P
        if ev.left() <= 0
            break
        end
        prey  = ev.bestX;
        xMean = mean(X, 1);
        energy = E0 * log(1 / rand);                % energy factor
        if energy > 1
            % Interacting: a random subset of the variables is changed.
            others = [1:i-1, i+1:P];
            j = others(randi(P - 1));
            nVar = min(dim, max(1, ceil((T - t) / T * rand * (dim - 2) + 2)));
            B = zeros(1, dim);
            B(randperm(dim, nVar)) = 1;
            C = randn * B;
            if rand > 0.5
                ref = xMean;
            else
                ref = rand(1, dim);
            end
            if f(j) < f(i)
                v = X(j,:) + C .* (ref - X(i,:));
            else
                v = X(i,:) + C .* (ref - X(j,:));
            end
        else
            scale = 2 * (exp(1) - exp(t / T));
            r = rand;
            if r < 1/3
                v = resting(X, prey, scale, i);
            elseif r > 2/3
                R  = resting(X, prey, scale, i);    % migrating
                beta = scale * sin(2*pi*rand);
                Hr = prey + beta * abs(xMean - prey);
                L  = 0.01 * abs(levy(dim));
                v  = -rand * R + rand * Hr - L .* (Hr - X(i,:));
            else
                beta = scale * sin(2*pi*rand);      % hunting
                Hp = prey + beta * abs(xMean - prey);
                r4 = rand;
                eta = exp(r4 * (1 - t) / T) * cos(2*pi*r4);
                v = Hp + eta * (Hp - round(rand) * X(i,:));
            end
        end
        v = clip01(v);
        fv = ev.eval(v);
        if fv < f(i)
            X(i,:) = v;
            f(i) = fv;
        end
    end
    ev.mark();
end
end

function v = resting(X, prey, scale, i)
z = X(randi(size(X, 1)), randi(size(X, 2)));        % one variable of one eel
alpha = scale * sin(2*pi*rand);
R = z + alpha * abs(z - prey);
v = R + randn * (R - round(rand) * X(i,:));
end

function s = levy(dim)
b = 1.5;
sigma = (gamma(1 + b) * sin(pi*b/2) / (gamma((1 + b)/2) * b * 2^((b - 1)/2)))^(1/b);
s = sigma * randn(1, dim) ./ abs(randn(1, dim)).^(1/b);
end
