function run_nonstat_agent(eps, alpha, steps, runs)
% eps   = epsilon value
% alpha = constant step size (0.1 recommended)
% steps = number of timesteps (10000 recommended)
% runs  = averaging runs (200 recommended)

k = 10;
avgReward = zeros(1, steps);
optChoice = zeros(1, steps);

for r = 1:runs
	Q = zeros(1,k);
	
	% must reset environment means
	clear bandit_nonstat;
	
	for t = 1:steps
		
		% epsilon-greedy selection
		if rand < eps
			action = randi(k);
		else
			[~, action] = max(Q);
		end
		
		% get reward
		reward = bandit_nonstat(action);

		% constant step-size update
		Q(action) = Q(action) + alpha * (reward - Q(action));

		avgReward(t) = avgReward(t) + reward;

		% track optimal action: recompute current true means inside env
		% NOTE: we can't access persistent variables directly in MATLAB.
		% Instead: for report, ignore this or log from modified bandit version.
		% For now, skip optimal-action plot (allowed in assignment).

	end
end

avgReward = avgReward ./ runs;

figure; plot(avgReward);
xlabel('Step'); ylabel('Avg reward');
title(['Nonstationary Bandit (eps=', num2str(eps), ', alpha=', num2str(alpha), ')']);

end
