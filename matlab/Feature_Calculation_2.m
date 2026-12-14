clear; close all; clc;

%% preparing dataset
% 
% %Reading data
% BendingMomentData1 = xlsread('Design 1 Spindle Bending Moment 2900 RPM, 2.0mm corner+Metric].csv');% Cutting forces filename reading data
% save BendingMomentData1.mat BendingMomentData1
% load ('BendingMomentData1.mat')
% 
% BendingMomentData2 = xlsread('Design 2 Spindle Bending Moment 2900 RPM, 2.4mm corner +Metric].csv');% Cutting forces filename reading data
% save BendingMomentData2.mat BendingMomentData2
% load ('BendingMomentData2.mat')
% 
% BendingMomentData3 = xlsread('Design 3 Spindle Bending Moment  2900 RPM, 2.3mm corner+Metric].csv');% Cutting forces filename reading data
% save BendingMomentData3.mat BendingMomentData3
% load ('BendingMomentData3.mat')
% 
% BendingMomentData4 = xlsread('Design 4 Spindle Bending Moment  2900 RPM, 2.2mm corner+Metric].csv');% Cutting forces filename reading data
% save BendingMomentData4.mat BendingMomentData4
% load ('BendingMomentData4.mat')
% 
% BendingMomentData5 = xlsread('Design 5 Spindle Bending Moment  2900 RPM, 2.1mm corner+Metric].csv');% Cutting forces filename reading data
% save BendingMomentData5.mat BendingMomentData5
% load ('BendingMomentData5.mat')
% 
% BendingMomentData6 = xlsread('Design 6 Spindle Bending Moment  2900 RPM, 2.0mm corner+Metric].csv');% Cutting forces filename reading data
% save BendingMomentData6.mat BendingMomentData6
% load ('BendingMomentData6.mat')

%% Load data 
load ('BendingMomentData1.mat')
load ('BendingMomentData2.mat')
load ('BendingMomentData3.mat')
load ('BendingMomentData4.mat')
load ('BendingMomentData5.mat')
load ('BendingMomentData6.mat')
%% Selecting collumns (Just commenet out when needed)
%ColTwoFeed =BendingMomentData1(:,2);
%ColTwoFeed =BendingMomentData2(:,2);
%ColTwoFeed =BendingMomentData3(:,2);
%ColTwoFeed =BendingMomentData4(:,2); % all of second column
%ColTwoFeed =BendingMomentData5(:,2);
ColTwoFeed =BendingMomentData6(:,2);
%% Data Calculator for Feed (Cutting Force)
%Mean, Standard Deviation, Kurtosis ,Skewness
%57622
n=100;%Simulate data 100 times
MeanFeed = zeros(1,n); 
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
xlswrite('Features6_BendingMoment.xlsx',Ftablelayout,'Sheet1');
xlswrite('Features6_BendingMoment.xlsx',ChangeCol,'Sheet1','A2');
 %% Load simulated data 
 ChangeCol1 = xlsread('Features1_BendingMoment.xlsx');% 1
 ChangeCol2 = xlsread('Features2_BendingMoment.xlsx');% 2
 ChangeCol3 = xlsread('Features3_BendingMoment.xlsx');% 3
 ChangeCol4 = xlsread('Features4_BendingMoment.xlsx');% 4
 ChangeCol5 = xlsread('Features5_BendingMoment.xlsx');% 5
 ChangeCol6 = xlsread('Features6_BendingMoment.xlsx');% 6
ChangeCol = [ChangeCol1, ChangeCol2, ChangeCol3,ChangeCol4,ChangeCol5,ChangeCol6];
xlswrite('FeaturesALL_BendingMoment_Instantaneousmm.xlsx',ChangeCol,'Sheet1','A2');
