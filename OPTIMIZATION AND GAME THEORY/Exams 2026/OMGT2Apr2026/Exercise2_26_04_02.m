
%% Clustering problem - Exercise 3 -exam 2025/04/3 

clear; close all; clc;

data = [ 12    9
         7    6
         2    7
         4    8
         3    6
         10   9
         4    6
         3.7    5
         3.5    7.8
         4      5.7
         1.8    6.5
         2.4    6.2
         2.6    7.2
          6     8 
         5      7
         7.5    7
          8      4
          6    3 ];
                  

l = size(data,1); % number of patterns

k=3;



%InitialCentroids=[6,4;6,3;1,5]; 

% InitialCentroids=[5,5;5,8;3,6]; 


InitialCentroids=[1,4;12,2;4,9]; % OPTIMAL?
 

 %InitialCentroids = 10*rand(k,2)
    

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
