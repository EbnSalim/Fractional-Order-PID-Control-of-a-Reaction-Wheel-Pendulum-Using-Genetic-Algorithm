clc;
global kp ki kd lam2 mu2  yyout 
nvars=5;
lb=[0.1 0.001 0.1 0.1 0.1];
ub=[200 250 250 2 2];
options = gaoptimset('PlotFcns', @gaplotbestf,'Display','iter', 'PopulationSize', 100,...
    'Generations',100,'CrossoverFraction',0.8,'MutationFcn',@mutationadaptfeasible,'HybridFcn', @fmincon, 'PopInitRange',[lb;ub]);

[x_best,j_best]=ga(@testnonlinearRWP2,nvars,[],[],[],[],lb,ub,[],options)


% ==========================================
% Best FOPID parameters
% ==========================================

kp   = x_best(1);
ki   = x_best(2);
kd   = x_best(3);
lam2 = x_best(4);
mu2  = x_best(5);

fprintf('\n========================================\n');
fprintf('Best FOPID Parameters\n');
fprintf('========================================\n');

fprintf('Kp     = %.6f\n',kp);
fprintf('Ki     = %.6f\n',ki);
fprintf('Kd     = %.6f\n',kd);
fprintf('Lambda = %.6f\n',lam2);
fprintf('Mu     = %.6f\n',mu2);
fprintf('Best Cost = %.6f\n',j_best);
% ==========================================
% Final simulation with best parameters
% ==========================================

sim('GAnonlinearRWP2');

t_FOPID = yout.time;
y_FOPID = yout.signals.values(:,2);

r_value = 0.1;
r_FOPID = r_value*ones(size(y_FOPID));

e_FOPID = r_FOPID-y_FOPID;
IAE_FOPID = trapz(t_FOPID,abs(e_FOPID));

ISE_FOPID = trapz(t_FOPID,e_FOPID.^2);
ess_FOPID = abs(r_value-y_FOPID(end));
peak_FOPID = max(y_FOPID);

OS_FOPID = ((peak_FOPID-r_value)/r_value)*100;

if OS_FOPID < 0
    OS_FOPID = 0;
end
tol = 0.02*r_value;

idx = find(abs(y_FOPID-r_value)>tol);

if isempty(idx)

    Ts_FOPID = 0;

elseif idx(end)<length(t_FOPID)

    Ts_FOPID = t_FOPID(idx(end)+1);

else

    Ts_FOPID = NaN;

end
cross_FOPID = sum(...
    (y_FOPID(1:end-1)-r_value).*...
    (y_FOPID(2:end)-r_value)<0);
info_FOPID = stepinfo(y_FOPID,t_FOPID,r_value);
disp(' ');
disp('MATLAB STEPINFO:');
disp(info_FOPID);
fprintf('\n');
fprintf('=============================================\n');
fprintf('       FOPID CONTROLLER RESULTS\n');
fprintf('=============================================\n');

fprintf('Kp                 = %.6f\n',kp);
fprintf('Ki                 = %.6f\n',ki);
fprintf('Kd                 = %.6f\n',kd);
fprintf('Lambda             = %.6f\n',lam2);
fprintf('Mu                 = %.6f\n',mu2);

fprintf('---------------------------------------------\n');

fprintf('Best Cost          = %.6f\n',j_best);
fprintf('IAE                = %.6f\n',IAE_FOPID);
fprintf('ISE                = %.6f\n',ISE_FOPID);
fprintf('Overshoot          = %.4f %%\n',OS_FOPID);
fprintf('Settling Time      = %.4f s\n',Ts_FOPID);
fprintf('Steady-State Error = %.8f\n',ess_FOPID);
fprintf('Peak Value         = %.6f\n',peak_FOPID);
fprintf('Crossings          = %d\n',cross_FOPID);

fprintf('=============================================\n');

disp(' ');
disp('MATLAB STEPINFO:');
disp(info_FOPID);
figure;

plot(t_FOPID,y_FOPID,'LineWidth',2);

hold on;

plot(t_FOPID,r_FOPID,'--','LineWidth',1.5);

grid on;

xlabel('Time (s)');
ylabel('Pendulum Angle (rad)');

title('Reaction Wheel Pendulum Response Using FOPID Controller');

legend('FOPID Response','Reference');

hold off;