%Check_EncMovieFiles

%------------------------------------------------------------
% def folder loading
mfn = mfilename('fullpath');
[pn_main, fn_main] = fileparts(mfn);
fn_datalocation = [fn_main,'_datalocation.mat'];
if exist([pn_main '\' fn_datalocation],'file')
    load([pn_main '\' fn_datalocation]);
end

try
    [fn1,pn1] = uigetfile(pn_def,'Select 1st merged_movies.mat');
catch
    [fn1,pn1] = uigetfile('','Select 1st merged_movies.mat');
end
pn_def = pn1;
save([pn_main '\' fn_datalocation],'pn_def');
%------------------------------------------------------------

load([pn1, fn1]);
List_fn_mov_cat1 = List_fn_mov_cat;

[fn2,pn2] = uigetfile(pn_def,'Select 2nd merged_movies.mat');
load([pn2, fn2]);
List_fn_mov_cat2 = List_fn_mov_cat;

fprintf('Data1 includes %d movies\n',numel(List_fn_mov_cat1));
fprintf('Data2 includes %d movies\n',numel(List_fn_mov_cat2));

counter = 0;
for ii = 1:numel(List_fn_mov_cat1)
    fprintf('1st #%d movie file is %s\n',ii,List_fn_mov_cat1{ii});
    fprintf('2nd #%d movie file is %s\n',ii,List_fn_mov_cat2{ii});
    if ~strcmp(List_fn_mov_cat1{ii},List_fn_mov_cat2{ii})
        fprintf('These files are different\n\n');
        counter = counter+1;
    else
        fprintf('\n')
    end
end
if counter >= 1
    fprintf('%d files are diffrent\n',counter);
else
    fprintf('All files are the same\n');
end
