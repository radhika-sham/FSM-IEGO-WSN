function fibonacci_search(ev, dim, opt)
%FIBONACCI_SEARCH Local refinement around the best candidate, Eqs. (21)-(26) and (40).
%   The two trial points are full priority vectors on the line from a to b. All
%   variables move together, so one call uses only opt.fibK evaluations. These
%   evaluations are counted in the budget of the optimization.
k = opt.fibK;
F = ones(1, k + 1);                    % F(i+1) holds F_i, with F_0 = F_1 = 1
for i = 3:k+1
    F(i) = F(i-1) + F(i-2);            % Eq. (21)
end

s = 2 * rand(1, dim) - 1;
a = clip01(ev.bestX - opt.delta * s);  % Eq. (40)
b = clip01(ev.bestX + opt.delta * s);

ev.track = false;                      % trial points do not replace the best solution
ratio = F(k-1) / F(k+1);               % F_{k-2} / F_k
x = a + ratio * (b - a);   fx = ev.eval(x);     % Eq. (22)
y = b - ratio * (b - a);   fy = ev.eval(y);     % Eq. (23)
for j = 3:k-1
    ratio = F(k-j+1) / F(k-j+3);       % F_{k-j} / F_{k-j+2}
    if fx > fy                         % move the interval to the right
        a = x;
        x = y;  fx = fy;
        y = b - ratio * (b - a);  fy = ev.eval(y);          % Eq. (25)
    else                               % move the interval to the left
        b = y;
        y = x;  fy = fx;
        x = a + ratio * (b - a);  fx = ev.eval(x);          % Eq. (24)
    end
end
ev.track = true;
ev.eval((x + y) / 2);                  % Eq. (26), kept only when its fitness is lower
end
