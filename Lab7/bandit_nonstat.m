function value = bandit_nonstat(action)
% Non-stationary 10-armed bandit
% Each true mean performs an independent random walk
% Global state shared across calls

persistent trueMeans;

% init 10 means equal to 0
if isempty(trueMeans)
	trueMeans = zeros(1,10);
end

% reward ~ N(trueMeans(a), 1)
value = trueMeans(action) + randn;

% random walk update: N(0, 0.01)
trueMeans = trueMeans + 0.01 * randn(1,10);

end
