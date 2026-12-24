%Check_DataBase

%------------------------------------------------------------
% def folder loading
mfn = mfilename('fullpath');
[pn_main, fn_main] = fileparts(mfn);
fn_datalocation = [fn_main,'_datalocation.mat'];
if exist([pn_main '\' fn_datalocation],'file')
    load([pn_main '\' fn_datalocation]);
end

try
    [fn1,pn1] = uigetfile(pn_def,'Select 1st DataBase_RFMap_b.mat');
catch
    [fn1,pn1] = uigetfile('','Select 1st DataBase_RFMap_b.mat');
end
pn_def = pn1;
save([pn_main '\' fn_datalocation],'pn_def');
%------------------------------------------------------------

load([pn1, fn1]);
DataBase1 = DataBase;

[fn2,pn2] = uigetfile(pn_def,'Select 1st DataBase_RFMap_b.mat');
load([pn2, fn2]);
DataBase2 = DataBase;

if numel(DataBase1)>1
    fprintf('DataBase1 includes %d datasets\n',numel(DataBase1));
    id_dataset1 = input('Type detaset# to compare\n');
else
    id_dataset1 = 1;
end
if numel(DataBase2)>1
    fprintf('DataBase2 includes %d datasets\n',numel(DataBase2));
    id_dataset2 = input('Type detaset# to compare\n');
else
    id_dataset2 = 1;
end

fprintf('DataBase1 size is %s\n', num2str(size(DataBase1{id_dataset1}.input.RFMap)));
fprintf('DataBase2 size is %s\n', num2str(size(DataBase2{id_dataset2}.input.RFMap)));

Diff = (DataBase2{id_dataset2}.input.RFMap - DataBase1{id_dataset1}.input.RFMap).^2;
DiffSum = sum(Diff(:));

if DiffSum == 0
    fprintf('The two RFs are the same\n');
else
    fprintf('Sum difference is %d\n',DiffSum);
end