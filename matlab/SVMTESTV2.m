clear; close all; clc;

%% preparing dataset
load fisheriris
species_num = grp2idx(species);


%Reading data
CuttingForceData = xlsread('CuttingForce.xlsx');% Cutting forces filename reading data
save CuttingForceData.mat CuttingForceData
load ('CuttingForceData.mat')
%%
%classifying data
%X=randn(57622,8); %Create random variables for noise 
%X(:,[1,3,5,7])=CuttingForceData(1:end,:); % Adding random useless features into data
    %create labelsn=100;%Simulate data 100 times
ColFiveFeed =CuttingForceData(:,2);
%% Data Calculator for Feed (Cutting Force)
%Mean, Standard Deviation, Kurtosis ,Skewness
%57622
n=100;%Simulate data 100 times
MeanFeed = zeros(1,n); 
for i=1:n
        rand_number(:,i)=randperm(100);
        RANDO_Feed=ColFiveFeed(i,:)+rand_number(i,:); %Add noise to feed data 
        FeedData(1,i) =mean(RANDO_Feed);%calc mean of feed
        FeedData(2,i) =std(RANDO_Feed); %Standard Deviation
        FeedData(3,i) =kurtosis(RANDO_Feed);%Kurtosis
        FeedData(4,i) =skewness(RANDO_Feed);%Skewness
        FeedData(5,i) =var(RANDO_Feed);
        FeedData(6,i) =max(RANDO_Feed);
        FeedData(7,i) =sum(RANDO_Feed);
end
ChangeCol=transpose(FeedData);

% binary classification ??? ??? ?? 100??...
%X(:,[1,3,5,7]) = ChangeCol(1:100,:); % 1, 3, 5, 7 ? feature? ??? ??? feature? ??.
y = species_num(1:100);

rand_num = randperm(100);
X_train = ChangeCol(rand_num(1:80),:);
y_train = y(rand_num(1:round(0.8*length(rand_num))),:);

X_test = ChangeCol(rand_num(81:100),:);
y_test = y(rand_num(round(0.8*length(rand_num))+1:end),:);
%% CV partition

c = cvpartition(y_train,'k',5);
%% feature selection

opts = statset('display','iter');
classf = @(train_data, train_labels, test_data, test_labels)...
    sum(predict(fitcsvm(train_data, train_labels,'KernelFunction','rbf'), test_data) ~= test_labels);

[fs, history] = sequentialfs(classf, X_train, y_train, 'cv', c, 'options', opts,'nfeatures',2);
%% Best hyperparameter

X_train_w_best_feature = X_train(:,fs);

Md1 = fitcsvm(X_train_w_best_feature,y_train,'KernelFunction','rbf','OptimizeHyperparameters','auto',...
      'HyperparameterOptimizationOptions',struct('AcquisitionFunctionName',...
      'expected-improvement-plus','ShowPlots',true)); % Bayes' Optimization ??.


%% Final test with test set
X_test_w_best_feature = X_test(:,fs);
test_accuracy_for_iter = sum((predict(Md1,X_test_w_best_feature) == y_test))/length(y_test)*100

%% hyperplane ??

figure;
hgscatter = gscatter(X_train_w_best_feature(:,1),X_train_w_best_feature(:,2),y_train);
hold on;
h_sv=plot(Md1.SupportVectors(:,1),Md1.SupportVectors(:,2),'ko','markersize',8);


% test set? data? ?? ??? ????.

gscatter(X_test_w_best_feature(:,1),X_test_w_best_feature(:,2),y_test,'rb','xx')

% decision plane
XLIMs = get(gca,'xlim');
YLIMs = get(gca,'ylim');
[xi,yi] = meshgrid([XLIMs(1):0.01:XLIMs(2)],[YLIMs(1):0.01:YLIMs(2)]);
dd = [xi(:), yi(:)];
pred_mesh = predict(Md1, dd);
redcolor = [1, 0.8, 0.8];
bluecolor = [0.8, 0.8, 1];
pos = find(pred_mesh == 1);
h1 = plot(dd(pos,1), dd(pos,2),'s','color',redcolor,'Markersize',5,'MarkerEdgeColor',redcolor,'MarkerFaceColor',redcolor);
pos = find(pred_mesh == 2);
h2 = plot(dd(pos,1), dd(pos,2),'s','color',bluecolor,'Markersize',5,'MarkerEdgeColor',bluecolor,'MarkerFaceColor',bluecolor);
uistack(h1,'bottom');
uistack(h2,'bottom');
legend([hgscatter;h_sv],{'X','Y','support vectors'})