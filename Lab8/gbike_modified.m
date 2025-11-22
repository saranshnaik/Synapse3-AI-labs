%--------------------------------------------------------------
% Modified Gbike Problem (Lab 8 - Problem 3)
% Free shuttle + Parking penalty
% Policy Iteration
%--------------------------------------------------------------

clear all; close all; clc;

Lamda = [3 4];	 % rental requests Poisson λ
lamda = [3 2];	 % returns Poisson λ

r = 10;			% reward per rental
t = 2;			 % transfer cost per bike
gam = 0.9;		 % discount factor

policy = zeros(21,21);
policy_stable = false;

while ~policy_stable
	V = policy_evaluation_gbike_modified(policy, Lamda, lamda, r, t, gam);
	[policy, policy_stable] = policy_improvement_gbike_modified(V, policy, Lamda, lamda, r, t, gam);
end

figure(1);

% ------------------ POLICY CONTOUR PLOT ------------------
subplot(2,1,1);
contour(policy, -5:5);
title('Optimal Policy (Modified: Free Shuttle + Parking Penalty)');
xlabel('Bikes at Location 2');
ylabel('Bikes at Location 1');
colorbar;
grid on;

% ------------------ VALUE FUNCTION SURFACE ------------------
subplot(2,1,2);
surf(V);
title('Value Function Surface (Modified Gbike Problem)');
xlabel('Bikes at Location 2');
ylabel('Bikes at Location 1');
zlabel('Value V(s)');
shading interp;
colorbar;
grid on;
	