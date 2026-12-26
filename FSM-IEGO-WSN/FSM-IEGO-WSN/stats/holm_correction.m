function pAdj = holm_correction(p)
%HOLM_CORRECTION Holm-Bonferroni adjusted p-values.
m = numel(p);
[ps, order] = sort(p(:));
adj = min(1, cummax((m:-1:1)' .* ps));
pAdj = zeros(size(p));
pAdj(order) = adj;
end
