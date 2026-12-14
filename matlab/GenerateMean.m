%{
function [MeanDataSet] = GenerateMean(rand_num=randperm(57622))
RANDO_Feed =ColTwoFeed(rand_num(1:end)); %Add noise to feed data 
Mean = mean(RANDO_Feed);%calc mean of feed
end


r = -5 + (5+5)*rand(10,1) % column with positive and negative numbers
r_1=ones(1,numel(r));
r_1(r>0)=r(r>0).*.5;
r_1(r<0)=r(r<0).*.7;
r_1
%}
y=ones (3,80);
QQ= y(2,:)*2
%yone =y(2,:)*2,y(3,:)*3; % choosees from 1-10

