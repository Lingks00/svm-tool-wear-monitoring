clc
clear

%Reading data
CuttingForceData = xlsread('CuttingForce.xlsx');% Cutting forces filename reading data
save CuttingForceData.mat CuttingForceData
load ('CuttingForceData.mat')

YData = xlsread('SVM_Y_labelsTWO.xlsx');% Cutting forces filename reading data
save YData.mat YData
load ('YData.mat')

%classifying data
X=randn(57622,8); %Create random variables for noise 
X(:,[1,3,5,7])=CuttingForceData(1:end,:); % Adding random useless features into data
    %create labelsn=100;%Simulate data 100 times
y=YData(1:end);
ColFiveFeed =X(:,5);
%% Data Calculator for Feed (Cutting Force)
%Mean, Standard Deviation, Kurtosis ,Skewness

n=100;%Simulate data 100 times
MeanFeed = zeros(1,n); 
for i=1:n
        rand_num(:,i)=randperm(57622);
        RANDO_Feed=ColFiveFeed(rand_num(n:end)); %Add noise to feed data 
        FeedData(1,i) =mean(RANDO_Feed);%calc mean of feed
        FeedData(2,i) =std(RANDO_Feed); %Standard Deviation
        FeedData(3,i) = kurtosis(RANDO_Feed);%Kurtosis
        FeedData(4,i) =skewness(RANDO_Feed);%Skewness
        FeedData(5,i) =var(RANDO_Feed);
        FeedData(6,i) =max(RANDO_Feed);
        FeedData(7,i) =sum(RANDO_Feed);


end
ChangeCol=transpose(FeedData);
%% Devide into Train/ Test set 80:20 ratio


%XX=randn(100,10); %Create random variables for noise 
%XX(:,[1,3,5,7])=ChangeCol(1:100,:); % Adding random useless features into data

rand_numT= randperm(100);
rand_numTT= randperm(100);

X_train= ChangeCol(rand_numTT(1:80),:);
y_train= YData(rand_numT(1:80),:);

X_test=ChangeCol(rand_numTT(81:100),:);
y_test= YData(rand_numT(81:100),:);



%% CV Partition
c=cvpartition(y_train,'k',5); %Feed CV partition 

%% Feature selection
opts=statset('display','iter');
classf =@(train_data, train_labels, test_data, test_labels)...
    sum(predict(fitcsvm(train_data, train_labels, 'KernelFunction','rbf'),test_data)~=test_labels);
[fs,history]=sequentialfs(classf ,X_train,y_train,'cv',c,'options',opts,'nfeatures',2)

%%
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
legend([hgscatter;h_sv],{'setosa','versicolor','support vectors'})
