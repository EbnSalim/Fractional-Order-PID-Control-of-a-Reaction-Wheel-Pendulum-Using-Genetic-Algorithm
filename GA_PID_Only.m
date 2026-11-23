clc;
global kp ki kd yyout 
nvars=3;
lb=[0.1 0.001 0.1];
ub=[100 200 100];
options=gaoptimset('PlotFcns',@gaplotbestf,'Display','iter','PopulationSize', 100,'Generations',100,'CrossoverFractio',0.8,'MutationFcn',@mutationgaussian,'HybridFcn', @fmincon);
[x_best,j_best]=ga(@RWP000001,nvars,[],[],[],[],lb,ub,[],options)


% Best PID parameters
% =========================================

kp = x_best(1);
ki = x_best(2);
kd = x_best(3);

fprintf('\n====================================\n');
fprintf('Best PID Parameters\n');
fprintf('====================================\n');
fprintf('Kp = %.6f\n',kp);
fprintf('Ki = %.6f\n',ki);
fprintf('Kd = %.6f\n',kd);
fprintf('Best Cost = %.6f\n',j_best);

% =========================================
% Final simulation with best PID parameters
% =========================================

sim('GAnonlinearRWP');

% Extract final response
t_PID = yout.time;
y_PID = yout.signals.values(:,2);

% Reference
r_value = 0.1;
r_PID = r_value*ones(size(y_PID));

% Error
e_PID = r_PID-y_PID;

% =========================================
% Error indices
% =========================================

IAE_PID = trapz(t_PID,abs(e_PID));
ISE_PID = trapz(t_PID,e_PID.^2);

% =========================================
% Steady-state error
% =========================================

ess_PID = abs(r_value-y_PID(end));

% =========================================
% Overshoot
% =========================================

peak_PID = max(y_PID);

OS_PID = ((peak_PID-r_value)/r_value)*100;

if OS_PID < 0
    OS_PID = 0;
end

% =========================================
% Settling time - 2 percent
% =========================================

tol = 0.02*r_value;

idx = find(abs(y_PID-r_value)>tol);

if isempty(idx)
    Ts_PID = 0;
elseif idx(end) < length(t_PID)
    Ts_PID = t_PID(idx(end)+1);
else
    Ts_PID = NaN;
end

% =========================================
% Reference crossings
% =========================================

cross_PID = sum( ...
    (y_PID(1:end-1)-r_value).* ...
    (y_PID(2:end)-r_value) < 0);

% =========================================
% MATLAB step information
% =========================================

info_PID = stepinfo(y_PID,t_PID,r_value);

% =========================================
% Display numerical results
% =========================================

fprintf('\n====================================\n');
fprintf('PID PERFORMANCE RESULTS\n');
fprintf('====================================\n');

fprintf('IAE                = %.6f\n',IAE_PID);
fprintf('ISE                = %.6f\n',ISE_PID);
fprintf('Overshoot          = %.4f %%\n',OS_PID);
fprintf('Settling Time      = %.4f s\n',Ts_PID);
fprintf('Steady-State Error = %.8f\n',ess_PID);
fprintf('Peak Value         = %.6f rad\n',peak_PID);
fprintf('Crossings          = %d\n',cross_PID);

fprintf('\nMATLAB STEPINFO:\n');
disp(info_PID);

% =========================================
% Response plot
% =========================================

figure;

plot(t_PID,y_PID,'LineWidth',2);
hold on;

plot(t_PID,r_PID,'--','LineWidth',1.5);

grid on;

xlabel('Time (s)');
ylabel('Pendulum Angle (rad)');
title('Reaction Wheel Pendulum Response Using Optimized PID');
legend('PID Response','Reference');

hold off;
