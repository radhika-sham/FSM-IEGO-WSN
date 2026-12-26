function [near, d] = assign_members(net, nodes, heads)
%ASSIGN_MEMBERS Nearest CH of each node. near is the position inside heads.
[d, near] = min(net.D(nodes, heads), [], 2);
[isHead, where] = ismember(nodes, heads);
near(isHead) = where(isHead);   % a CH belongs to its own cluster
d(isHead) = 0;
end
