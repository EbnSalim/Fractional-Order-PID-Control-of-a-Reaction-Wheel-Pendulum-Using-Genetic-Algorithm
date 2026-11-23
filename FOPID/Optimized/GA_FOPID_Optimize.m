clc;
global kp ki kd lam2 mu2  yyout 
nvars=5;
lb=[0.1 0.001 0.1 0.1 0.1];
ub=[350 500 150 2 2];
options = gaoptimset('PlotFcns', @gaplotbestf, 'Display', 'iter', 'PopulationSize', 100, 'Generations', 100, 'CrossoverFraction', 0.8, 'MutationFcn', @mutationadaptfeasible, 'HybridFcn', @fmincon, 'PopInitRange', [lb; ub]);
[x_best,j_best]=ga(@testnonlinearRWP2,nvars,[],[],[],[],lb,ub,[],options)
 
%% ============================================================
% FINAL SIMULATION USING OPTIMAL FOPID PARAMETERS
% =============================================================
% Best parameters obtained from GA
kp   = x_best(1);
ki   = x_best(2);
kd   = x_best(3);
lam2 = abs(x_best(4));
mu2  = abs(x_best(5));
% Display optimal controller parameters
fprintf('\n=============================================\n');
fprintf(' OPTIMIZED FOPID PARAMETERS\n');
fprintf('=============================================\n');
fprintf('Kp       = %.6f\n',kp);
fprintf('Ki       = %.6f\n',ki);
fprintf('Kd       = %.6f\n',kd);
fprintf('Lambda   = %.6f\n',lam2);
fprintf('Mu       = %.6f\n',mu2);
fprintf('Best Cost = %.6f\n',j_best);
fprintf('=============================================\n');
%% Run final simulation
sim('GAnonlinearRWP2');
%% Extract final response
y = yout.signals.values(:,2);
t = yout.time;
y = y(:);
t = t(:);
%% Reference value
r_value = 0.1;
%% Error
error = r_value - y;
%% ISE
ISE = trapz(t,error.^2);
%% Steady-state error
ess = abs(r_value - y(end));
%% Peak value and peak time
[peak,peak_index] = max(y);
peak_time = t(peak_index);
%% Overshoot
OS_percent = ((peak-r_value)/abs(r_value))*100;
 
% Prevent negative overshoot
if OS_percent < 0
    OS_percent = 0;
end
%% Oscillation count / reference crossings
c = sum((y(1:end-1)-r_value).*(y(2:end)-r_value) < 0);
%% ============================================================
% SETTLING TIME (2% criterion)
% =============================================================
tolerance = 0.02*abs(r_value);
index_out = find(abs(y-r_value) > tolerance,1,'last'); 
if isempty(index_out)
    settling_time = 0;
 
elseif index_out < length(t)
    settling_time = t(index_out+1);
else
    settling_time = Inf;
end
%% ============================================================
% RISE TIME (10% to 90%)
% =============================================================
y10 = 0.1*r_value;
y90 = 0.9*r_value;
index10 = find(y >= y10,1,'first');
index90 = find(y >= y90,1,'first');
if ~isempty(index10) && ~isempty(index90)
    rise_time = t(index90)-t(index10);
else
    rise_time = NaN;
end
%% ============================================================
% DISPLAY PERFORMANCE RESULTS
% =============================================================
fprintf('\n=============================================\n');
fprintf(' FINAL RESPONSE PERFORMANCE\n');
fprintf('=============================================\n');
fprintf('ISE                = %.8f\n',ISE);
fprintf('Rise Time          = %.6f s\n',rise_time);
fprintf('Settling Time      = %.6f s\n',settling_time);
fprintf('Peak Value         = %.6f rad\n',peak);
fprintf('Peak Time          = %.6f s\n',peak_time);
fprintf('Overshoot          = %.4f %%\n',OS_percent);
fprintf('Steady-State Error = %.8f\n',ess);
fprintf('Oscillations       = %d\n',c);
fprintf('=============================================\n');
%% ============================================================
% FINAL RESPONSE PLOT
% =============================================================
figure;
plot(t,y,'LineWidth',2);
hold on;
plot(t,r_value*ones(size(t)),'--','LineWidth',1.5);
grid on;
xlabel('Time (s)');
ylabel('Pendulum Angle (rad)');
title('Optimized FOPID Controller Response');
legend('System Response','Reference');
hold off;
Best Cost