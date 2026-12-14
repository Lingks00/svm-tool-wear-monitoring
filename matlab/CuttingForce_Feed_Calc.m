clc
clear

%Reading data
CuttingForceData = xlsread('CuttingForce.xlsx');% Cutting forces filename reading data
save CuttingForceData.mat CuttingForceData
load ('CuttingForceData.mat')

%classifying data
X=randn(57622,8); %Create random variables for noise 
X(:,[1,3,5,7])=CuttingForceData(1:end,:); % Adding random useless features into data

ColTwoFeed =X(:,3);
%% Data Calculator for Feed (Cutting Force)
%Mean, Standard Deviation, Kurtosis ,Skewness
n=100;%Simulate data 100 times
MeanFeed = zeros(1,n); 
for i=1:n
        rand_num(:,i)=randperm(57622);
        RANDO_Feed=ColTwoFeed(rand_num(n:end)); %Add noise to feed data 
        MeanFeed(1,i) =mean(RANDO_Feed);%calc mean of feed
        StdFeed(2,i) =std(RANDO_Feed);
        kurFeed(3,i) = kurtosis(RANDO_Feed);
        SkewFeed(4,i) =skewness(RANDO_Feed);
end


%{
%% CV Partition
c=cvpartition(RANDO_Feed,'k',5); %Feed CV partition 

%% Feature selection
opts=statset('display','iter');
fun=@(train_data, train_labels, test_data, test_labels)...
    sum(predict(fitcsvm(train_data, train_labels, 'KernelFunction','rbf'),test_data)~=test_labels);
[fs,history]=sequentialfs(fun,RANDO,RANDO_Feed,'cv',c,'options',opts,'nfeatures',2)

%}
