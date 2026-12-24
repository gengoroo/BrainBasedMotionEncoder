% Settings

clear;
%-------------------------------------------------------------------------
% 初期フォルダ
clear;close all;
fn_m = mfilename('fullpath');
[pn_m, fn_m] = fileparts(fn_m);
pn_def = [];
if exist([pn_m '\datapath.mat'],'file')
    load([pn_m '\datapath.mat']);
end
pn_def = uigetdir(pn_def,'Select AVI pn\n');
if pn_def~=0
    save([pn_m '\datapath.mat'],'pn_def');
end
%-------------------------------------------------------------------------

inputFolder = pn_def;
[pn_parent, pn_current] = fileparts(inputFolder);
outputFolder = [pn_parent, '\' pn_current '_Resized'];
outputSize = input('Type [Height, Width] size in a vector');

if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

% Get AVI files
folder_structure = input('1: In this filder 2: In subfolders [export to single folder] \n');
switch folder_structure
    case 1
        files = dir(fullfile(inputFolder, '*.avi'));
    case 2
        files = dir(fullfile(inputFolder, '*', '*.avi'));
end


for i = 1:numel(files)

    inputFile = fullfile(files(i).folder, files(i).name);
    outputFile = fullfile(outputFolder, files(i).name);

    v = VideoReader(inputFile);
    w = VideoWriter(outputFile, 'Motion JPEG AVI');
    w.FrameRate = v.FrameRate;

    open(w);

    while hasFrame(v)
        frame = readFrame(v);
        frame = imresize(frame, outputSize);
        writeVideo(w, frame);
    end

    close(w);

    fprintf('Completed: %s\n', files(i).name);
end