clc
clear

%Reading data
CuttingForceData = xlsread('CuttingForce.xlsx');% Cutting forces filename reading data
save CuttingForceData.mat CuttingForceData
load ('CuttingForceData.mat')

%classifying data
X=randn(57622,8); %Create random variables for noise 
X(:,[1,3,5,7])=CuttingForceData(1:end,:); % Adding random useless features into data

ColONETime =X(:,1);
ColTwoFeed =X(:,3);
ColThreeFeed =X(:,5);
%% Data Calculator for Normal (Cutting Force)

%Mean, Standard Deviation, Kurtosis ,Skewness
n=100;%Simulate data 100 times
MeanNor = zeros(1,n); 
for i=1:n
        rand_num(:,i)=randperm(57622);
        RANDO_Nor=ColThreeFeed(rand_num(n:end)); %Add noise to feed data 
        MeanNor(:,i) =mean(RANDO_Nor);%calc mean of feed
        StdNor(:,i) =std(RANDO_Nor);
        kurNor(:,i) = kurtosis(RANDO_Nor);
        SkewNor(:,i) =skewness(RANDO_Nor);
end


%% Data Calculator for Feed (Cutting Force)
%Mean, Standard Deviation, Kurtosis ,Skewness
n=100;%Simulate data 100 times
MeanFeed = zeros(1,n); 
for i=1:n
        rand_num(:,i)=randperm(57622);
        RANDO_Feed=ColTwoFeed(rand_num(n:end)); %Add noise to feed data 
        MeanFeed(:,i) =mean(RANDO_Feed);%calc mean of feed
        StdFeed(:,i) =std(RANDO_Feed);
        kurFeed(:,i) = kurtosis(RANDO_Feed);
        SkewFeed(:,i) =skewness(RANDO_Feed);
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
