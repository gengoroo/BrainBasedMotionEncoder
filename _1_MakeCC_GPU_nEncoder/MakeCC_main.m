%MakeCC_main
clear;
%------------------------------------------------------------
% def folder loading
mfn = mfilename('fullpath');
[pn_main, fn_main] = fileparts(mfn);
fn_datalocation = [fn_main,'_datalocation.mat'];
if exist([pn_main '\' fn_datalocation],'file')
    load([pn_main '\' fn_datalocation]);
end

folder_style = input('Is folder style 1: grandparant folder/category folder/avi files 2: parent folder/CategoryName_***.avi, just enter = 2 \n');
if isempty(folder_style)
    folder_style = 2;
end

try
    pn_crop2 = uigetdir(pn_def,'select the grandparent or parent folder that includes avi files to encode\n');
catch
    pn_crop2 = uigetdir('','select the grandparent or parent that includes avi files to encode');
end
pn_def = pn_crop2;
save([pn_main '\' fn_datalocation],'pn_def');
%------------------------------------------------------------
% prepare movie folder
switch folder_style
    case 1
        fprintf('Merging the subfolders to make "merged" folder\n');
        pn_merged = merge_cat_folders(pn_crop2);
        pn_crop2 = pn_merged;
    case 2
end
%------------------------------------------------------------
fprintf('Type enter only for default setting if "just enter" option is avaiable\n');

[void, pn_label] = fileparts(pn_crop2);
fprintf('pn_label for 3Ch folder is %s\n',pn_label);

List = dir(fullfile(pn_crop2,'*avi'));
vidObj = VideoReader([pn_crop2 '\' List(1).name]);
Size_movie = [vidObj.Height, vidObj.Width, vidObj.BitsPerPixel];
MovieXYsizeFinal = [Size_movie(1),Size_movie(2)];%2026.11.27
%----------------------------------------------------------------------
% Basic Configuration

tag_RFMap = [];

fprintf('\n1. When encoders are generated from movie data, movies are NOT resized before processing\n');
fprintf('2. To use natural encoders, movies NEED to be resized to find the best scale\n');
fprintf('ex, PTZ sample movie NEED to be resized to [200, 200]\n');

MovieXYresize = input('\nTo resize movies, type XY size ex, [180 ,180]. Just enter = do not resize\n');%2026.11.27 added
if ~isempty(MovieXYresize)
    MovieXYsizeFinal = MovieXYresize;% overwritten
end

yn_flip_T = input('flip ON-OFF sequence in filter? y/n Just enter=n','s');
if isempty('yn_flip_T')
    yn_flip_T = 'n';
end

yn_invert_IM = input('invert image pixel intensity in filter? y/n Just enter=n','s');
if isempty('yn_invert_IM')
    yn_invert_IM = 'n';
end

yn_align_T = input('invert [*-1] image pixel intensity of such opposie Encoders? y/n Just enter=n','s');
if isempty('yn_align_T')
    yn_align_T = 'n';
end

NsubGrid = input('Resolution of encoding = N subGrid/one encoder XY size [>=2],  Just enter=3');
if isempty(NsubGrid)
    NsubGrid = 3;
end

% cc mode selection
id_cc_mode = input('1: sum of CC 2: max of CC 3:3Dcc[]=1\n');%2023.12.21
if isempty(id_cc_mode)
    id_cc_mode = 1;
end
switch id_cc_mode
    case 1
        cc_mode = 'sum';
    case 2
        cc_mode = 'max';
    case 3
        cc_mode = '3Dcc';
end
tag = [tag_RFMap, '_' cc_mode];

% Configuration of FPS
SideEncoder_input = [];
Range_frame = [];%default, needed to avoid error %2026_11_08
fprintf('\nMovies will be divided into 3 short cuts for analysis, one cut should be longer than the motion encoder\n');
fprintf('Otherwize, the program will return an error during encoding\n');
cut_duration = input('\nDuration [sec] of a movie cut for analysis, just enter = 0.6\n');% 2026.11.30
if isempty(cut_duration)
    cut_duration = 0.6;% 2026.11.30
end
fprintf('\nScenes are cut into %d sec, the 2nd cut is used\n',cut_duration);
sec_filter_frame = input('\nType sec/frame of encoder, just enter =0.025[=32% predictive than input movie]');
if isempty(sec_filter_frame)
    sec_filter_frame = 0.025;
end
yn_check = input(['Are movie encoders not longer than ' num2str(cut_duration/sec_filter_frame) ' frames = [1 movie cut /1 encorder frame]?, just enter = y\n'],'s');

%----------------------------------------------------------------------
% Loading DataBase, which includes Encoders

yn_RFMap = input('Select RFMap y/n  y: load a RFMap file generated from movies n: use RFMap from animals, just enter =n \n','s');

if yn_RFMap == 'y'% Use modeled encoders

    tag = ['SIFT', tag];

    if ~exist('pn_RFmap_def','var')
        pn_RFmap_def = pn_def;
    end
    try
        [fn_RFMap_SOM, pn_RFmap_SOM] = uigetfile(pn_RFmap_def,'select "DataBase_RFMap_b.mat" ');
    catch
        [fn_RFMap_SOM, pn_RFmap_SOM] = uigetfile('','select "DataBase_RFMap_b.mat" ');
    end
    fn_full_RFMap = [pn_RFmap_SOM, fn_RFMap_SOM];
    pn_RFmap_def = pn_RFmap_SOM;
    save([pn_main '\' fn_datalocation],'pn_def','pn_RFmap_def');
    
    load(fn_full_RFMap);
    DataBase_original = DataBase;
    for id_dataset = 1:numel(DataBase_original)
        ListEncSize(id_dataset) = size(DataBase_original{id_dataset}.input.RFMap,1);
    end
    fprintf('List of Encoder size are %s\n',num2str(ListEncSize));

    nDataset = numel(DataBase_original);
    for id_dataset = 1:nDataset  
        clear DataBase;
        DataBase{1} = DataBase_original{id_dataset};
        fn_full_RFMap_series{id_dataset} = ...
            [fn_full_RFMap(1:end-4), '_dataset' num2str(id_dataset), '.mat'];% fill NaN RF with neibour's RFs 2026_11_05 to avoid error, fn_full_RFMap update
        save(fn_full_RFMap_series{id_dataset},'DataBase');

        [RFMap_filled, ListNaN] = fill_nan_RF(DataBase{1}.input.RFMap);% fill NaN RF with neibour's RFs 2026_11_05 to avoid error
        if ~isempty(ListNaN)
            DataBase{1}.input.RFMap = RFMap_filled;
            fn_full_RFMap_series{id_dataset} = ...
                [fn_full_RFMap_series{id_dataset}(1:end-4), '_nanfill.mat'];% fill NaN RF with neibour's RFs 2026_11_05 to avoid error, fn_full_RFMap update
            save(fn_full_RFMap_series{id_dataset},'DataBase');% fill NaN RF with neibour's RFs 2026_11_05 to avoid error fn_full_RFMap update
        end
    end

else% Use natural encoders
    tag = ['Nat', tag];

    fn_full_RFMap_series{1} = [pn_main,'\DataBase_Dipole_Rank.mat'];
    if ~exist(fn_full_RFMap_series{1},'file')
        fprintf('DataBase_Dipole_Rank.mat is not present in the code folder, load manually\n');
        [fn_RFMap_nat, pn_RFmap_nat] = uigetfile(pn_RFmap_def,'select "DataBase_RFMap_b.mat" ');
        fn_full_RFMap_series{1} = [pn_RFmap_nat, fn_RFMap_nat];
    end
    load(fn_full_RFMap_series{1});

    MF = DataBase2Encoder(DataBase,'keyword','600ms','SelRank',{'A','S'},'Range_frame',1:24);
    DataBase{1,1}.input = MF;
    Range_frame = 1:24;

    ListEncSize = size(DataBase{1,1}.input.RFMap,1);
    fprintf('Encoder size is %d\n',ListEncSize);
end

% Configuration of Encoders
factor = Size_movie(1)/MovieXYsizeFinal(1);
fprintf('Encoder size are %s\n',num2str(ListEncSize));
fprintf('Movie is resized from %d to %d\n', Size_movie(1), MovieXYsizeFinal(1));
if yn_RFMap == 'y'
    fprintf('If movie is resized by 1/%d, modeled encoder needs to be resized to ctranspose([%s;%s])\n', factor, num2str(round(ListEncSize/factor)), num2str(round(ListEncSize/factor)));
    SideEncoder_resize = input('\nTo resize Encoders, type final XY size for single Encoder:[ ,  ] or multiple Encoders:[   ,  ;   ,  ;   ,   ]. Just enter = do not resize\n');%2026.11.27 added
else
    SideEncoder_resize = input('\nTo resize Encoders, type final XY size like [ ,  ]. Just enter = do not resize\n');%2026.11.27 added
end

yn_TrimRF = input('y:Trim Encoder to fit movie size n:Trim movies to fit Encoder, just enter = n\n','s');%2026_10_31
if isempty(yn_TrimRF)
    yn_TrimRF = 'n';
end
%----------------------------------------------------------------------

%processing start
%----------------------------------------------------------------------
%----------------------------------------------------------------------
%Modify RFs and Extracting Encorder parameters for configuring f_MakeMovieFilterSeq3x3_cube_GPU_nEncoder
fprintf('Movie size [obtained from 1st avi file] is %s\n',num2str(Size_movie));
for id_dataset = 1:numel(fn_full_RFMap_series)
    load(fn_full_RFMap_series{id_dataset},'DataBase');
    if ~isempty(SideEncoder_resize)
        SideEncoder_resize_input = SideEncoder_resize(id_dataset,:);
    else
        SideEncoder_resize_input = [];
    end
    [fn_full_RFMap_series{id_dataset}, nSection_series(id_dataset,:)] = ...
        adjust_Enc(fn_full_RFMap_series{id_dataset}, DataBase, SideEncoder_resize_input, MovieXYsizeFinal, yn_TrimRF);%save new fn_full_RFMap
end
%----------------------------------------------------------------------

%----------------------------------------------------------------------
% Encoding movie data
fprintf('\nEncoding movie data\n');
if numel(fn_full_RFMap_series)>=2%batch mode
    yn_batch_mode = 'y';
    nWorkers_manual = 0;%auto select, if negative, manual select
else
    yn_batch_mode = 'n';
    nWorkers_manual = -1;%auto select, if negative, manual select
end

for id_dataset = 1:numel(fn_full_RFMap_series)
    %1
    fprintf('\nCurrent %d of %d\n', id_dataset, numel(fn_full_RFMap_series));
    [pn_CC_series{id_dataset}, tag_series{id_dataset}] = ...
        f_MakeMovieFilterSeq3x3_cube_GPU_nEncoder(pn_crop2,'yn_flip_T',yn_flip_T,'yn_invert_IM',yn_invert_IM,...
        'fn_full_RFMap',fn_full_RFMap_series{id_dataset},'tag',tag,'cc_mode',cc_mode,...
        'nSection',nSection_series(id_dataset,:),'XYsizeFinal',MovieXYsizeFinal,'MovieXYresize',MovieXYresize,...
        'Range_frame',Range_frame,'yn_align_T',yn_align_T,'sec_filter_frame',sec_filter_frame,...
        'cut_duration',cut_duration,'NsubGrid',NsubGrid,'nWorkers_manual',nWorkers_manual,...
        'yn_batch_mode',yn_batch_mode);

    %2
    fprintf('\nIntegrating CC outputs to be exported as .mat files\n');
    fn_tag = ['_dataset', num2str(id_dataset)];
    delete(gcp('nocreate'));
    fn_full_CC_hyper_stack_series{id_dataset} = ...
        f_Make_hyper_CC_var3X3_rev2_f1(pn_CC_series{id_dataset},'yn_skip_fig','y','fn_tag',fn_tag);

    %3
    fprintf('\nExporting integrated CC outputs as images\n');
    f_Write_hyper_CC_var3x3x3Ch(fn_full_CC_hyper_stack_series{id_dataset});

    %4
    fprintf('\nReorganizing the exported CC image files\n');
    if yn_batch_mode == 'y'
        selector = 3;
    else
        selector = input('1: XYT 2: XY3Ch x 3 files  3: XY1Ch x 9 files 4: XY1Ch in 3x3 grid bigimage  []=3 \n');
    end
    pn_export_3Ch{id_dataset} = ...
        reorganoize_output_im(pn_crop2, pn_CC_series{id_dataset}, pn_label, selector, ...
        ['_para' num2str(id_dataset), tag_series{id_dataset},]);

    % save code
    [void, pn_main_last] = fileparts(pn_main);
    mkdir([pn_export_3Ch{id_dataset}, '\', pn_main_last]);
    copyfile(pn_main, [pn_export_3Ch{id_dataset}, '\', pn_main_last]);

    rmdir(pn_CC_series{id_dataset},'s');

    nStep = min(id_dataset, 8 - (numel(fn_full_RFMap_series) - id_dataset));
    if id_dataset == numel(fn_full_RFMap_series)
        nStep = 8;
    end
    FinishBeep('nStep', nStep);
end

%--------------------------------------------------------------------------

%--------------------------------------------------------------------------

%--------------------------------------------------------------------------

% optional
if 1==2
    if sel_start ==5
    addpath([pn_main,'\Make_Single_imds_from_mat']);
    Make_single_imds_from_CC_hyper_stack;
    end
    
    if sel_start ==6
        addpath([pn_main,'\Make_Single_imds_from_mat']);
        Make_single_var_imds_from_CC_hyper_stack;
    end
end
