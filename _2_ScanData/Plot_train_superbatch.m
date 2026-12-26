%Plot_train_superbatch
clear;
%------------------------------------------------------------
mfn = mfilename('fullpath');
[pn_main, fn_main] = fileparts(mfn);

addpath([pn_main,'\OffMatchAnalysis']);%2026_10_30; for 'make_imds_simple' is not accessible error 
%2026_10_30; for 'config_Layer' and 'calc_score' included 

pn_def = '';
fn_datalocation = [fn_main,'_datalocation.mat'];
if exist([pn_main '\' fn_datalocation],'file')
    load([pn_main '\' fn_datalocation]);
end
try
    pn_def = uigetdir(pn_def,'defalt folder');
catch
    pn_def = uigetdir('','defalt folder');
end
save([pn_main '\' fn_datalocation],'pn_def');
%------------------------------------------------------------
filtersize  = input('filtersize, [hyper:sq(nEncoders), rev-hyper:sq(nGrid)/ scalar=same values, vector=specify each\n');
stride  = input('stride, just enter: stride=filtersize [typical]/ scalar=same values, vector=specify each\n');

if isempty(stride)
    stride = filtersize;
end

List_rand = input('Type List_rand init# to divide train vs validation, just enter = 10\n');% randstate for dividing train vs test, mutivalues OK
if isempty(List_rand)
    List_rand = 10;
end

yn_fast_mode = input('yn_fast_mode step0.01=>0.1, y/n, just enter = n\n','s');
if isempty(yn_fast_mode)
    yn_fast_mode = 'n';
end

nWorkers_manual = input('Manual set nWorkers, just enter = 2\n');
if isempty(nWorkers_manual)
    nWorkers_manual = 2;
end
%------------------------------------------------------------   

ListPn_super = uigetdir2(pn_def, 'muliselect');
ListPn_sub = uigetdir2(ListPn_super{1}, 'muliselect');

if isscalar(filtersize)
    List_filtersize = repmat(filtersize,1,numel(ListPn_super));
else
    List_filtersize = filtersize;
end

if isscalar(stride)
    List_stride = repmat(stride,1,numel(ListPn_super));
else
    List_stride = stride;
end

if numel(List_filtersize) ~= numel(ListPn_super)
    error('filtersizes are not provided properly\n');
end
if numel(List_stride) ~= numel(ListPn_super)
    error('strides are not provided properly\n');
end

for id_super = 1:numel(ListPn_super)
    fprintf('Current: %s\n',ListPn_super{id_super});
    for id_sub = 1:numel(ListPn_sub)
        [a, b1] = fileparts(ListPn_sub{id_sub});
        [void, b2] = fileparts(a);
        ListPn{id_sub} = [ListPn_super{id_super}, '\' b2 '\' b1];
    end
    Plot_train_batch('ListPn',ListPn,'filtersize',List_filtersize(id_super),'stride',List_stride(id_super),...
        'List_rand',List_rand,'yn_fast_mode',yn_fast_mode,'nWorkers_manual',...
        nWorkers_manual,'yn_beep','n');

    nStep = min(id_super, 8 - (numel(ListPn_super) - id_super));
    if id_super == numel(ListPn_super)
        nStep = 8;
    end
    FinishBeep('nStep', nStep);
end
