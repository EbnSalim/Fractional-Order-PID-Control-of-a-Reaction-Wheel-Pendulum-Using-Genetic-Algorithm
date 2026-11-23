function j = testnonlinearRWP2(x)
global kp ki kd lam2 mu2 yout yyout
% Parameters from GA
kp = x(1);
ki = x(2);
kd = x(3);
lam2 = abs(x(4));
mu2  = abs(x(5));
a=78;
bp=1.08;
br=198;
% Run simulation
sim('GAnonlinearRWP2')
% Extract output
y = yout.signals.values(:,2);
t = yout.time;
% Reference value
r_value = 0.1;
% 1) Error calculation
error = r_value - y;
% ISE (Integral Square Error)
ISE = trapz(t, error.^2);
% 2) Performance metrics
yss = r_value;
peak = max(y);
% Overshoot (%)
%OS_percent = ((peak - yss) / yss) * 100;
OS_percent = ((peak - yss) / abs(yss)) * 100;
if OS_percent < 0
    OS_percent = 0;
end
% Oscillations count (zero-crossings)
c = sum((y(1:end-1) - yss) .* (y(2:end) - yss) < 0);
% Steady-state error
ess = abs(r_value - y(end));
% 3) Penalty function
penalty = 0;
% Overshoot penalty 10%
if OS_percent > 10 % try with 10
    penalty = penalty + 5* (OS_percent - 10)^2;
end
% Oscillation penalty
if c > 3
    penalty = penalty + 1 * (c - 3)^2;
end
% Steady-state error penalty 
penalty = penalty + 30 * ess^2;
% 4) Final cost function
j = ISE + penalty;
end