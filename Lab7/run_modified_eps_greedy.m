function run_modified_eps_greedy(eps, alpha, steps, runs)
% Modified epsilon-greedy for nonstationary bandit
% eps   = exploration probability
% alpha = constant step size (0.05 - 0.2 recommended)
% steps = time steps (>= 10000)
% runs  = averaging runs (>= 200)

k = 10;

avgReward = zeros(1, steps);

for r = 1:runs
	Q = zeros(1, k);		% value estimates
	clear bandit_nonstat;   % IMPORTANT: reset true means in environment
	
	for t = 1:steps

		% choose action: epsilon-greedy
		if rand < eps
			action = randi(k);
		else
			[~, action] = max(Q);
		end

		% receive reward from nonstationary environment
		reward = bandit_nonstat(action);

		% constant step-size update
		Q(action) = Q(action) + alpha * (reward - Q(action));

		% accumulate reward
		avgReward(t) = avgReward(t) + reward;
	end
end

avgReward = avgReward ./ runs;

% ---- plot ----
figure;
plot(avgReward, 'LineWidth', 1.3);
xlabel('Time Step');
ylabel('Average Reward');
title(['Modified epsilon-greedy (eps=', num2str(eps), ', alpha=', num2str(alpha), ')']);
grid on;

end
