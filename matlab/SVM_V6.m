clear; close all; clc;

%% preparing dataset
load fisheriris
species_num = grp2idx(species);

%Reading data
CuttingForceData1 = xlsread('CuttingForce1_2.5mm_Corner.xlsx');% Cutting forces filename reading data
save CuttingForceData1.mat CuttingForceData1
load ('CuttingForceData1.mat')

CuttingForceData2 = xlsread('CuttingForce2_2.4mm_Corner.csv');% Cutting forces filename reading data
save CuttingForceData2.mat CuttingForceData2
load ('CuttingForceData2.mat')

CuttingForceData3 = xlsread('CuttingForce3_2.3mm_Corner.csv');% Cutting forces filename reading data
save CuttingForceData3.mat CuttingForceData3
load ('CuttingForceData3.mat')

CuttingForceData4 = xlsread('CuttingForce4_2.2mm_Corner.csv');% Cutting forces filename reading data
save CuttingForceData4.mat CuttingForceData4
load ('CuttingForceData4.mat')

CuttingForceData5 = xlsread('CuttingForce5_2.1mm_Corner.csv');% Cutting forces filename reading data
save CuttingForceData5.mat CuttingForceData5
load ('CuttingForceData5.mat')

CuttingForceData6 = xlsread('CuttingForce6_2.0mm_Corner.csv');% Cutting forces filename reading data
save CuttingForceData6.mat CuttingForceData6
load ('CuttingForceData6.mat')

%% Load data 
load ('CuttingForceData1.mat')
load ('CuttingForceData2.mat')
load ('CuttingForceData3.mat')
load ('CuttingForceData4.mat')
load ('CuttingForceData5.mat')
load ('CuttingForceData6.mat')
%% Selecting collumns (Just commenet out when needed)
%ColTwoFeed =CuttingForceData1(:,2);
%ColTwoFeed =CuttingForceData2(:,2);
%ColTwoFeed =CuttingForceData3(:,2);
%ColTwoFeed =CuttingForceData4(:,2); % all of second column
%ColTwoFeed =CuttingForceData5(:,2);
ColTwoFeed =CuttingForceData6(:,2);
%% Data Calculator for Feed (Cutting Force)
%Mean, Standard Deviation, Kurtosis ,Skewness
%57622
n=100;%Simulate data 100 times

MeanFeed = zeros(1,n); 
%ColTwo=transpose(ColTwoFeed);

% for zz=1:100
%     for z=1:57622
%     rand_number(z,:)=ColTwoFeed(z,:)+randperm(9,1);
%     end
% RANDO_Feed(:,zz)=rand_number;
% end
     %rng ('shuffle','combRecursive')
for i=1:100    
       rng ('shuffle')
%     for z=1:57622
%      rand_number(z,:)=ColTwoFeed(z,:)+randperm(10,1);
%     end
    rand_number = awgn(ColTwoFeed,1);
             tempMean =mean(rand_number);%Mean
             tempStd =std(rand_number); %Standard Deviation
             tempKur =kurtosis(abs(rand_number));%Kurtosis
             tempSkew =skewness(rand_number);%Skewness
             tempVar =var(rand_number);%variance
             tempMax =max(rand_number);%maximum
             tempSum =sum(rand_number);%sum
    FeedData(1,i)=tempMean; 
    FeedData(2,i)=tempStd; 
    FeedData(3,i)=tempKur;
    FeedData(4,i)=tempSkew;
    FeedData(5,i)=tempVar;
    FeedData(6,i)=tempMax;
    FeedData(7,i)=tempSum;
    ChangeCol=FeedData;   
end
          

ChangeCol=transpose(FeedData);

%% Write data into an Excell sheet (Data includes random noise from first 100 samples)
%Change to write more 
Ftablelayout={'Mean','Standard Deviation','Kurtosis','Skewness','Variance','Maximum','Sum'};
xlswrite('Features6_CuttingForce.xlsx',Ftablelayout,'Sheet1');
xlswrite('Features6_CuttingForce.xlsx',ChangeCol,'Sheet1','A2');
%% Load simulated data 
 ChangeCol = xlsread('Features6_CuttingForce.xlsx');% Cutting forces filename reading data
 load ('CuttingForceData6.mat')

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
      'expected-improvement-plus','ShowPlots',true)); % Bayes' Optimization ??. % show plot = true to show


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
title('Hyperplane of Cutting Force Data 2.0mm')
%xlabel('Best feature 1 (Mean)')
xlabel('Best feature 1 (Variance)')
%ylabel('Best feature 2 (Standard Deviation)')
ylabel('Best feature 2 (Sum)')  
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
CM=confusionchart(predict(Md1,X_test_w_best_feature),y_test,'Title','Confusion matrix Design 2.0mm','ColumnSummary','off')

%ROC Curve
[labels_test,PostProbs,sys_pred] = predict(Md1,X_test_w_best_feature);
[Xtest_ROC,Ytest_ROC,Ttest_ROC,AUCtest_ROC,OPTROCPT_test] = perfcurve(y_test,PostProbs(:,2),'true'); %Compute the standard ROC curve using the scores from the SVM model.
figure
% hold on
plot(Xtest_ROC,Ytest_ROC)
xlabel('False positive rate'); ylabel('True positive rate');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
title(['ROC Curves for 2.0mm dataset, AUC = ', num2str(AUCtest_ROC),', accuracy = ', num2str(test_accuracy_for_iter),'%'])

%% Precision and Recall

Precision =(m(2,2))/(m(2,2)+m(1,2))
Recall =  (m(2,2))/(m(2,2)+m(2,1))
FM=(2*Recall*Precision)/(Recall+Precision)