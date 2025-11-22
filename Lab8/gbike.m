%----------------------------------------------
% Gbike bicycles on rental 
% Value iteration method
% Ref: Reinforcement Learning, Sutton and Barto
% Course: CS308 Artificial Intelligence
% Author: Pratik Shah
% Date: 15 Jan, 2019
% Winter 2019, IIITV
% Gandhinagar
%----------------------------------------------

clear all;
close all;

Lamda = [3 4]; % Rental request arrival
lamda = [3 2]; % Return 

r = 10; % 10 rupee rental reward
t = 2; % 2 rupee transfer fees 

policy = zeros(21,21); % Initial policy of no transfer
gam = 0.9;

policystable = false;
count = 0;

while ~policystable
	V = policy_evaluation_gbike(policy, Lamda, lamda, r, t, gam);
	[policy, policystable] = policy_improvement_gbike(V, policy, Lamda, lamda, r, t, gam);
	count = count + 1;
end

figure(1);

% ---- Policy Plot ----
subplot(2,1,1);
contour(policy, [-5:5]);
title('Optimal Policy (Movement from Location 1 to Location 2)');
xlabel('Bikes at Location 2');
ylabel('Bikes at Location 1');
colorbar;
grid on;

% ---- Value Function Plot ----
subplot(2,1,2);
surf(V);
title('Value Function Surface');
xlabel('Bikes at Location 2');
ylabel('Bikes at Location 1');
zlabel('Value V(s)');
shading interp;
colorbar;
grid on;
