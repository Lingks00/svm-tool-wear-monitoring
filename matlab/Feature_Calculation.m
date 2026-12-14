clear; close all; clc;

%% preparing dataset

% %Reading data
% SpindlePowerData1 = xlsread('Design 1 Spindle power 2900 RPM, 2.5mm corner+Metric].csv');% Cutting forces filename reading data
% save SpindlePowerData1.mat SpindlePowerData1
% load ('SpindlePowerData1.mat')
% 
% SpindlePowerData2 = xlsread('Design 2 Spindle power 2900 RPM, 2.4mm corner +Metric].csv');% Cutting forces filename reading data
% save SpindlePowerData2.mat SpindlePowerData2
% load ('SpindlePowerData2.mat')
% 
% SpindlePowerData3 = xlsread('Design 3 Spindle power 2900 RPM, 2.3mm corner+Metric].csv');% Cutting forces filename reading data
% save SpindlePowerData3.mat SpindlePowerData3
% load ('SpindlePowerData3.mat')
% 
% SpindlePowerData4 = xlsread('Design 4 Spindle power 2900 RPM, 2.2mm corner+Metric].csv');% Cutting forces filename reading data
% save SpindlePowerData4.mat SpindlePowerData4
% load ('SpindlePowerData4.mat')
% 
% SpindlePowerData5 = xlsread('Design 5 Spindle power 2900 RPM, 2.1mm corner+Metric].csv');% Cutting forces filename reading data
% save SpindlePowerData5.mat SpindlePowerData5
% load ('SpindlePowerData5.mat')
% 
% SpindlePowerData6 = xlsread('Design 6 Spindle power 2900 RPM, 2.0mm corner+Metric].csv');% Cutting forces filename reading data
% save SpindlePowerData6.mat SpindlePowerData6
% load ('SpindlePowerData6.mat')

%% Load data 
load ('SpindlePowerData1.mat')
load ('SpindlePowerData2.mat')
load ('SpindlePowerData3.mat')
load ('SpindlePowerData4.mat')
load ('SpindlePowerData5.mat')
load ('SpindlePowerData6.mat')
%% Selecting collumns (Just commenet out when needed)
%ColTwoFeed =SpindlePowerData1(:,2);
%ColTwoFeed =SpindlePowerData2(:,2);
%ColTwoFeed =SpindlePowerData3(:,2);
%ColTwoFeed =SpindlePowerData4(:,2); % all of second column
%ColTwoFeed =SpindlePowerData5(:,2);
ColTwoFeed =SpindlePowerData6(:,2);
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
xlswrite('Features6_SpindlePower.xlsx',Ftablelayout,'Sheet1');
xlswrite('Features6_SpindlePower.xlsx',ChangeCol,'Sheet1','A2');
 %% Load simulated data 
 ChangeCol1 = xlsread('Features1_SpindlePower.xlsx');% 1
 ChangeCol2 = xlsread('Features2_SpindlePower.xlsx');% 2
 ChangeCol3 = xlsread('Features3_SpindlePower.xlsx');% 3
 ChangeCol4 = xlsread('Features4_SpindlePower.xlsx');% 4
 ChangeCol5 = xlsread('Features5_SpindlePower.xlsx');% 5
 ChangeCol6 = xlsread('Features6_SpindlePower.xlsx');% 6
ChangeCol = [ChangeCol1, ChangeCol2, ChangeCol3,ChangeCol4,ChangeCol5,ChangeCol6];
xlswrite('FeaturesALLspindlepower_InstantaneouskW.xlsx',ChangeCol,'Sheet1','A2');
