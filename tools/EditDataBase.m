% EditDataBase
clear;
%------------------------------------------------------------
% def folder loading
mfn = mfilename('fullpath');
[pn_main, fn_main] = fileparts(mfn);
fn_datalocation = [fn_main,'_datalocation.mat'];
if exist([pn_main '\' fn_datalocation],'file')
    load([pn_main '\' fn_datalocation]);
end
try
    [fn_data1, pn_data1] = uigetfile(pn_def,'Select 1st DataBase.m\n');
catch
    [fn_data1, pn_data1] = uigetfile('','Select 1st DataBase.m');
end
pn_def = pn_data1;
save([pn_main '\' fn_datalocation],'pn_def');
%------------------------------------------------------------

load([pn_data1, fn_data1]);
DataBase1 = DataBase;
[fn_data2, pn_data2] = uigetdir(pn_def,'Select 2nd DataBase.m');
DataBase2 = DataBase;
clear DataBase;

fprintf('1st has %d datasets\n',numel(DataBase1));
fprintf('2nd has %d datasets\n',numel(DataBase2));

dataset1 = input('Which dataset to pick from DataBase1\n');
dataset2 = input('Which dataset to pick from DataBase2\n');

DataBase{1} = DataBase1{dataset1};
DataBase{2} = DataBase1{dataset2};

pn_save = uigetdir(pn_data1, 'Select folder to save');
save([pn_save, '\' fn_data1 '_combine.mat'],'DataBase');
fprintf('Combined DataBase saved\n');