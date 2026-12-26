function x = clip01(x)
%CLIP01 Keep the priorities inside [0,1].
x = min(max(x, 0), 1);
end
