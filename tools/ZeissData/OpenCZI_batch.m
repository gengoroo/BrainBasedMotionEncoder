clear;
close all;

fn_m = mfilename('fullpath');
[pn_m, fn_m] = fileparts(fn_m);
pn_def = [];
if exist([pn_m '\datapath.mat'],'file')
    load([pn_m '\datapath.mat']);
end

try
    path = uigetdir(pn_def, 'select pn_def');
catch
    path = uigetdir('', 'select pn_def');
end

pn_def = path;
save([pn_m '\datapath.mat'],'pn_def');

FileList = dir(fullfile(pn_def, '*.czi'));

ListCh = input('Select Ch list to convert, just enter = [1, 2]\n');
if isempty(ListCh)
    ListCh = [1, 2];
end
nPixBlock = input('nPix of one block, just enter = 200\n');
if isempty(nPixBlock)
    nPixBlock = 200;
end
nFrameBlock = input('nFrame from 1st of one file, just enter = all\n');

ListErrorNumber = [];
for id_file = 1:numel(FileList)
    path = FileList(id_file).folder;
    file = FileList(id_file).name;

    fn_short = erase(file, {'ell','_Airyscan Processing','ito'});
    fn_short = replace(fn_short, 'mRaspberry', 'mRb');
    fn_short = replace(fn_short, 'GFP', 'G');

    try
        OpenCZI('path', path, 'file', file,'yn_batch','y','ListCh',ListCh,'nPixBlock',nPixBlock,'nFrameBlock',nFrameBlock,...
        'tag',fn_short)
    catch
        fprintf('Error file %d:%s\n',id_file,file);
        ListErrorNumber = [ListErrorNumber, id_file];
    end
end
fprintf('Error files are\n');
for ii = 1:numel(ListErrorNumber)
    fprintf('%d: %s\n',ListErrorNumber(ii),FileList(ii).name);
end
