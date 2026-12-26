function heads = decode_heads(x, eligibleIdx, K)
%DECODE_HEADS Priority vector to cluster heads, Eqs. (5) and (6).
%   The eligible nodes are sorted by priority and the top K become CHs.
[~, order] = sort(x(eligibleIdx), 'descend');
k = min(K, numel(eligibleIdx));
heads = eligibleIdx(order(1:k));
heads = heads(:);
end
