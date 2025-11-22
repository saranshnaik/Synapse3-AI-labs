function run_binary_bandit(banditFunc, eps, steps, runs)
% banditFunc = @binaryBanditA or @binaryBanditB
% eps = epsilon (e.g. 0.1)
% steps = number of steps per run
% runs = averaging runs

avgReward = zeros(1, steps);
optChoice = zeros(1, steps);

% get true probabilities from the given file by inspecting once
% (not necessary for assignment, but helps compute optimal action)
if isequal(func2str(banditFunc), 'binaryBanditA')
	trueP = [0.1, 0.2];
else
	trueP = [0.8, 0.9];
end
bestAction = find(trueP == max(trueP), 1);

for r = 1:runs
	Q = zeros(1,2);
	N = zeros(1,2);

	for t = 1:steps
		
		% epsilon greedy
		if rand < eps
			action = randi(2);
		else
			[~, action] = max(Q);
		end

		reward = banditFunc(action);

		% sample-average update
		N(action) = N(action) + 1;
		Q(action) = Q(action) + (reward - Q(action)) / N(action);

		avgReward(t) = avgReward(t) + reward;
		optChoice(t) = optChoice(t) + (action == bestAction);
	end
end

avgReward = avgReward ./ runs;
optChoice = (optChoice ./ runs) * 100;

figure; plot(avgReward); xlabel('Step'); ylabel('Avg reward');
title(['Average Reward: ', func2str(banditFunc)]);

figure; plot(optChoice); xlabel('Step'); ylabel('% Optimal');
title(['% Optimal Action: ', func2str(banditFunc)]);

end
