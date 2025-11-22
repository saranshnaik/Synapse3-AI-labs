%-------------------------------------------------------------
% 4x3 Gridworld Value Iteration (Stochastic Actions)
% CS308 Artificial Intelligence - Lab 8
%-------------------------------------------------------------

clear all; clc;

gamma = 0.99;
theta = 1e-4;

% Grid dimensions
W = 4; H = 3;

% Walls & Terminals
wall = [2 2];					% (col=2,row=2) blocking cell
terminal_states = [4 3; 4 2];	% (4,3)=+1, (4,2)=-1
terminal_rewards = [1, -1];

% Possible actions
A = ['U','D','L','R'];

% Rewards to test
reward_list = [-2, 0.1, 0.02, 1];

for rwd = reward_list
	fprintf("\n=========================================\n");
	fprintf("Value Iteration with step reward = %.3f\n", rwd);

	% Initialize V(s)
	V = zeros(H, W);

	% Iterate until convergence
	while true
		delta = 0;
		V_old = V;

		for row = 1:H
			for col = 1:W
				% Skip wall
				if row==wall(2) && col==wall(1)
					continue;
				end
				% Skip terminals
				if is_terminal(col,row, terminal_states)
					continue;
				end

				best_q = -inf;

				% Evaluate all actions
				for a = A
					q = 0;
					outcomes = transition(col,row,a,wall,W,H);

					for k = 1:size(outcomes,1)
						ns = outcomes(k,1:2);
						p  = outcomes(k,3);

						if is_terminal(ns(1), ns(2), terminal_states)
							r = terminal_reward(ns, terminal_states, terminal_rewards);
						else
							r = rwd;
						end

						q = q + p * (r + gamma * V_old(ns(2),ns(1)));
					end
					best_q = max(best_q, q);
				end

				V(row,col) = best_q;
				delta = max(delta, abs(V(row,col)-V_old(row,col)));
			end
		end

		if delta < theta
			break;
		end
	end

	disp("Final Value Function:")
	disp(V)
end

%--------------------------------------------------------------
function yes = is_terminal(x,y,terminal_states)
yes = any(terminal_states(:,1)==x & terminal_states(:,2)==y);
end

function r = terminal_reward(s, terminal_states, terminal_rewards)
idx = find(terminal_states(:,1)==s(1) & terminal_states(:,2)==s(2));
r = terminal_rewards(idx);
end

% Transition Model (Stochastic Actions)
function out = transition(x,y,action,wall,W,H)
INT=0.8; PERP=0.1;
moves = struct('U',[0 1],'D',[0 -1],'L',[-1 0],'R',[1 0]);

% Perpendicular moves
if action=='U' || action=='D'
	perp = ['L','R'];
else
	perp = ['U','D'];
end

dirs = [action perp(1) perp(2)];
probs = [INT PERP PERP];

out = [];
for i=1:3
	a = dirs(i);
	d = moves.(a);
	nx = x + d(1); ny = y + d(2);
	if nx<1 || nx>W || ny<1 || ny>H || (nx==wall(1)&&ny==wall(2))
		nx = x; ny = y;
	end
	out = [out; nx ny probs(i)];
end
end
