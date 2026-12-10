close all; clear; clc;


%% data 

A=[9  1 
    6  2
    7.0  1  
     1 4.5
    10  1
    4 3
    3.8 4
    2 6
    2 3];
    
   
B=[ 1  2.5
   7.5 2.5
   5  7 
   6  9
   7  4
   8.3 3
   9.3  3.4
   6.4 5
   3.5 8];


nA = size(A,1);
nB = size(B,1);

% training points
T = [A ; B]; 

%% Linear SVM - dual model (soft margin) - Exercise 5.4

% define the problem
C = 10 ;

y = [ones(nA,1) ; -ones(nB,1)]; % labels
l = length(y);
Q = zeros(l,l);
for i = 1 : l
    for j = 1 : l
        Q(i,j) = y(i)*y(j)*(T(i,:))*T(j,:)' ;
    end
end

% solve the problem
la = quadprog(Q,-ones(l,1),[],[],y',0,zeros(l,1),C*ones(l,1));

% compute vector w
wD = zeros(2,1);
for i = 1 : l
   wD = wD + la(i)*y(i)*T(i,:)'; 
end

% compute scalar b
indpos = find(la > 10^(-3));
ind = find(la(indpos) < C - 10^(-3));
i = indpos(ind(1));
bD = 1/y(i) - wD'*T(i,:)';

%% plot the solution 

xx = 0:0.1:10;
uuD = (-wD(1)/wD(2)).*xx - bD/wD(2);
vvD = (-wD(1)/wD(2)).*xx + (1-bD)/wD(2);
vvvD = (-wD(1)/wD(2)).*xx + (-1-bD)/wD(2);


plot(A(:,1),A(:,2),'bo',B(:,1),B(:,2),'r*',...
     xx,uuD,'k-',xx,vvD,'b-',xx,vvvD,'r-','Linewidth',1)
axis([0 10 0 10])
title('Optimal separating hyperplane with soft margin')

% Compute the support vectors

supp = find(la > 10^(-3));
suppA = supp(supp <= nA);
suppB = supp(supp > nA);

% Compute the errors xi


for i=1:l
    if (la(i) > C-0.001 & la(i)< C+0.001) 
        xi(i)= 1 - y(i)*(T(i,:)*wD +bD);
    else xi(i)=0;
    end
end