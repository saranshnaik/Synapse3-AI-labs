function [policy, policy_stable] = policy_improvement_gbike_modified(V, policy, Lamda, lamda, r, t, gam)

[m,n] = size(policy);

nn = 0:n-1;
P1 = exp(-Lamda(1))*(Lamda(1).^nn)./factorial(nn);
P2 = exp(-Lamda(2))*(Lamda(2).^nn)./factorial(nn);
P3 = exp(-lamda(1))*(lamda(1).^nn)./factorial(nn);
P4 = exp(-lamda(2))*(lamda(2).^nn)./factorial(nn);

policy_stable = true;
old_policy = policy;

for i=1:m
for j=1:n

	s1=i-1; s2=j-1;

	amin = -min(min(s2,20-s1),5);
	amax =  min(min(s1,20-s2),5);

	best_val = -1e9;
	best_a   = 0;

	for a = amin : amax

		% ------- movement cost with free shuttle -------
		if a > 0
			move_cost = t * max(0, a-1);
		else
			move_cost = t * abs(a);
		end

		% bike counts after movement
		s1_ = s1 - a;
		s2_ = s2 + a;

		% ------- parking cost -------
		parking = 0;
		if s1_ > 10, parking = parking + 4; end
		if s2_ > 10, parking = parking + 4; end

		R = -(move_cost + parking);

		% Expected next-state value
		Vs_ = 0;
		R_rent = 0;

		for n1=0:12
			for n2=0:14

				s1__ = s1_ - min(n1, s1_);
				s2__ = s2_ - min(n2, s2_);
				rent = (min(n1, s1_) + min(n2, s2_)) * r;

				for n3=0:12
					for n4=0:9

						s1___ = s1__ + min(n3, 20-s1__);
						s2___ = s2__ + min(n4, 20-s2__);

						p = P1(n1+1)*P2(n2+1)*P3(n3+1)*P4(n4+1);

						Vs_	 = Vs_	 + p * V(s1___+1, s2___+1);
						R_rent  = R_rent  + p * rent;

					end
				end
			end
		end

		val = R + R_rent + gam * Vs_;

		if val > best_val
			best_val = val;
			best_a = a;
		end
	end

	policy(i,j) = best_a;

end
end

if any(any(old_policy ~= policy))
	policy_stable = false;
end
