
%% Clustering problem - Exercise 2 -exam 2026/9/10 

clear; close all; clc;

data = [ 3    6
         2    8
         1    7
         2.7  6.3
         4.8  8
         4    6.7
         3.7   5.1
         3.5   7.8
         3.2   5.7
         1.8    6.5
         2.4    6.2
         2.6    7.2
          6     8 
         5.2    7.5
          9     7
          8      4
          9      5 ];
                  

l = size(data,1); % number of patterns

k=3;

%InitialCentroids=[1,3;2,5;4,1]; 

InitialCentroids=[6,2;0,2;8,4]; 

%InitialCentroids=[3,2;0,2;8,4]; % OPTIMAL

% InitialCentroids = 8*rand(k,2)
    

[x,cluster,v] = kmeans1(data,k,InitialCentroids)

 % plot centroids

 plot(x(1,1),x(1,2),'b*',x(2,1),x(2,2),'r*',x(3,1),x(3,2),'g*');
hold on

% plot cluster

c1 = data(cluster==1,:);
c2 = data(cluster==2,:);
c3 = data(cluster==3,:);
plot(c1(:,1),c1(:,2),'bo',c2(:,1),c2(:,2),'ro',c3(:,1),c3(:,2),'go');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [x,cluster,v] = kmeans1(data,k,InitialCentroids)

l = size(data,1); % number of patterns

% initialize centroids
x = InitialCentroids;

% initialize clusters
cluster = zeros(l,1);
for i = 1 : l
    d = inf;
    for j = 1 : k
        if norm(data(i,:)-x(j,:)) < d
            d = norm(data(i,:)-x(j,:));
            cluster(i) = j;
        end
    end
end

% compute the objective function value
vold = 0;
for i = 1 : l
    vold = vold + norm(data(i,:)-x(cluster(i),:))^2 ;
end

while true
    
    % update centroids
    for j = 1 : k
        ind = find(cluster == j);
        if isempty(ind)==0
            x(j,:) = mean(data(ind,:),1);
        end
    end
    
    % update clusters
    for i = 1 : l
        d = inf;
        for j = 1 : k
            if norm(data(i,:)-x(j,:)) < d
                d = norm(data(i,:)-x(j,:));
                cluster(i) = j;
            end
        end
    end

    % update objective function
    v = 0;
    for i = 1 : l
        v = v + norm(data(i,:)-x(cluster(i),:))^2 ;
    end
    
    % stopping criterion
    if vold - v < 1e-5
        break
    else
        vold = v;
    end 
end
end
