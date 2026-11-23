function j=testnonlinearRWP2(x)
global kp ki kd lam2 mu2  yyout
kp=x(1);
ki=x(2);
kd=x(3);
lam2=abs(x(4));
mu2=abs(x(5));
a=78;
bp=1.08;
br=198;
sim('GAnonlinearRWP2')
y=yout.signals.values(:,2);
t=yout.time;
r = 0.1*ones(size(y));
e=r-y;
j=trapz(t,abs(e));
end



