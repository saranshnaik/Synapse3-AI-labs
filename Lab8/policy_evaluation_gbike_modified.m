function [V] = policy_evaluation_gbike_modified(policy, Lamda, lamda, r, t, gam)

[m,n] = size(policy);

nn = 0:n-1;
P1 = exp(-Lamda(1))*(Lamda(1).^nn)./factorial(nn);
P2 = exp(-Lamda(2))*(Lamda(2).^nn)./factorial(nn);
P3 = exp(-lamda(1))*(lamda(1).^nn)./factorial(nn);
P4 = exp(-lamda(2))*(lamda(2).^nn)./factorial(nn);

V=zeros(m,n);
delta=10;
theta=0.1;

while delta > theta
	V_old = V;
	
	for i=1:m
		for j=1:n
			
			s1 = i-1; s2 = j-1;
			a = policy(i,j);

			%-----------------------------------------------------
			% 1. Movement cost WITH FREE SHUTTLE rule
			%-----------------------------------------------------
			if a > 0
				move_cost = t * max(0, a - 1);	% first bike free
			else
				move_cost = t * abs(a);		   % all cost when moving backward
			end
			
			% new bike counts after movement
			s1_ = s1 - a;
			s2_ = s2 + a;

			%-----------------------------------------------------
			% 2. Parking overflow cost
			%-----------------------------------------------------
			parking_cost = 0;
			if s1_ > 10, parking_cost = parking_cost + 4; end
			if s2_ > 10, parking_cost = parking_cost + 4; end

			R = -(move_cost + parking_cost);	 % immediate cost

			%-----------------------------------------------------
			% 3. Expected returns from rentals and next-state values
			%-----------------------------------------------------
			Vs_ = 0;
			R_rent = 0;

			for n1 = 0:12
				for n2 = 0:14
					
					s1__ = s1_ - min(n1, s1_);
					s2__ = s2_ - min(n2, s2_);
					
					rentals = (min(n1, s1_) + min(n2, s2_)) * r;

					for n3 = 0:12
						for n4 = 0:9
							
							s1___ = s1__ + min(n3, 20 - s1__);
							s2___ = s2__ + min(n4, 20 - s2__);
							
							p = P1(n1+1)*P2(n2+1)*P3(n3+1)*P4(n4+1);

							Vs_	 = Vs_	 + p * V_old(s1___+1, s2___+1);
							R_rent = R_rent + p * rentals;

						end
					end
				end
			end
			
			V(i,j) = R + R_rent + gam * Vs_;
		end
	end
	
	delta = max(max(abs(V_old - V)));
end
