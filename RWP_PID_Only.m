function j=RWP000001(x)
global kp ki kd yyout
kp=x(1);
ki=x(2);
kd=x(3);
a=78;
bp=1.08;
br=198;
sim('GAnonlinearRWP')
y=yout.signals.values(:,2);
t=yout.time;
r_value = 0.1;
r = r_value*ones(size(y));
e=r-y;
j=trapz(t,abs(e));
end



