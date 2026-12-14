clear; close all; clc;

%% preparing dataset
load fisheriris
species_num = grp2idx(species);

% %% Load simulated data 
%  ChangeCol1 = xlsread('Features1_CuttingForce.xlsx');% 1
%  ChangeCol2 = xlsread('Features2_CuttingForce.xlsx');% 2
%  ChangeCol3 = xlsread('Features3_CuttingForce.xlsx');% 3
%  ChangeCol4 = xlsread('Features4_CuttingForce.xlsx');% 4
%  ChangeCol5 = xlsread('Features5_CuttingForce.xlsx');% 5
%  ChangeCol6 = xlsread('Features6_CuttingForce.xlsx');% 6
% ChangeCol = [ChangeCol1, ChangeCol2, ChangeCol3,ChangeCol4,ChangeCol5,ChangeCol6];
% xlswrite('FeaturesALLFeed_CuttingForce.xlsx',ChangeCol,'Sheet1','A2');

%% Load data 
%ChangeCol = xlsread('FeaturesALLspindlepower_InstantaneouskW.xlsx');
ChangeCol = xlsread('FeaturesALL_BendingMoment_Instantaneousmm.xlsx');
%% Train Data
load fisheriris
species_num = grp2idx(species);

y = species_num(1:100);

rand_num = randperm(100);
X_train = ChangeCol(rand_num(1:50),:);
y_train = y(rand_num(1:round(0.5*length(rand_num))),:);
y_train = (y_train(:,1) == 1); 

X_test = ChangeCol(rand_num(51:100),:);
y_test = y(rand_num(round(0.5*length(rand_num))+1:end),:);
y_test = (y_test(:,1) == 1);

%% CV partition
c = cvpartition(y_train,'KFold',10);
% 10 fold validation 
%% feature selection
opts = statset('display','iter');
classf = @(train_data, train_labels, test_data, test_labels)...
    sum(predict(fitcsvm(train_data, train_labels,'KernelFunction','rbf'), test_data) ~= test_labels);

[fs, history] = sequentialfs(classf, X_train, y_train, 'cv', c, 'options', opts,'nfeatures',2);

%% Best hyperparameter
%fs = logical([1,1,0,0,0,0,0])
X_train_w_best_feature = X_train(:,fs);

Md1 = fitcsvm(X_train_w_best_feature,y_train,'KernelFunction','rbf','OptimizeHyperparameters','auto',...
      'HyperparameterOptimizationOptions',struct('AcquisitionFunctionName',...
      'expected-improvement-plus','ShowPlots',false)); % Bayes' Optimization ??. % show plot = true to show


%% Final test with test set
X_test_w_best_feature = X_test(:,fs);
test_accuracy_for_iter = sum((predict(Md1,X_test_w_best_feature) == y_test))/length(y_test)*100

%Comment out below
%% hyperplane ??
figure;
hgscatter = gscatter(X_train_w_best_feature(:,1),X_train_w_best_feature(:,2),y_train);
hold on;
h_sv=plot(Md1.SupportVectors(:,1),Md1.SupportVectors(:,2),'ko','markersize',8);

gscatter(X_test_w_best_feature(:,1),X_test_w_best_feature(:,2),y_test,'rb','xx')
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE TITILES 
title('Hyperplane of all Feed Cutting Force Data')
%xlabel('Best feature 1 (Mean)')
xlabel('Best feature 1 (Maximum of Design 1)')
%ylabel('Best feature 2 (Standard Deviation)')
ylabel('Best feature 2 (Maximum of Design 4)')  
%ylabel('Best feature 2 (Maximum)')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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

%% Confusion matrix 
[m,order]=confusionmat(predict(Md1,X_test_w_best_feature),y_test)

figure
CM=confusionchart(predict(Md1,X_test_w_best_feature),y_test,'Title','Confusion matrix of all Instantaneous Bending Moment Features','ColumnSummary','off')

%ROC Curve
[labels_test,PostProbs,sys_pred] = predict(Md1,X_test_w_best_feature);
[Xtest_ROC,Ytest_ROC,Ttest_ROC,AUCtest_ROC,OPTROCPT_test] = perfcurve(y_test,PostProbs(:,2),'true'); %Compute the standard ROC curve using the scores from the SVM model.
figure
% hold on
plot(Xtest_ROC,Ytest_ROC)
xlabel('False positive rate'); ylabel('True positive rate');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
title(['ROC Curve of all Instantaneous Bending  Moment dataset, AUC = ', num2str(AUCtest_ROC),', accuracy = ', num2str(test_accuracy_for_iter),'%'])

%% Precision and Recall and F-measure 

Precision =(m(2,2))/(m(2,2)+m(1,2))
Recall =  (m(2,2))/(m(2,2)+m(2,1))
FM=(2*Recall*Precision)/(Recall+Precision)