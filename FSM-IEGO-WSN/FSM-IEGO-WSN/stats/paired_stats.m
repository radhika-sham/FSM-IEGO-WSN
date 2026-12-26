function s = paired_stats(base, prop)
%PAIRED_STATS Paired comparison of a baseline with the proposed method over the same seeds.
%   Difference = baseline - proposed method. Cohen's d uses the pooled SD.
base = base(:);
prop = prop(:);
d = base - prop;
n = numel(d);
s.MeanDiff = mean(d);
s.SEM = std(d) / sqrt(n);
half = tinv(0.975, n - 1) * s.SEM;
s.CI_low  = s.MeanDiff - half;
s.CI_high = s.MeanDiff + half;
[~, s.p_ttest] = ttest(base, prop);
if any(d ~= 0)
    [s.p_wilcoxon, ~, info] = signrank(base, prop);
    s.W = info.signedrank;          % sum of the ranks of the positive differences
else
    s.p_wilcoxon = 1;
    s.W = 0;
end
s.CohensD = s.MeanDiff / sqrt((var(base) + var(prop)) / 2);
end
