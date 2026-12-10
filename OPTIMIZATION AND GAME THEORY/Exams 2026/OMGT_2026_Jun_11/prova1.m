A=[];
%r=1;
for theta=3*pi/2:0.01:2*pi
    r=-1/sin(theta);
u= -r*sin(theta);
v= -r*(1-cos(theta));
A=[A;u,v];
%plot(u,v) 
%hold
end
plot(A(:,1),A(:,2))