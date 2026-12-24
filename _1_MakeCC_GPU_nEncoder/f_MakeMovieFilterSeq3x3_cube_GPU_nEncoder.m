% Make MovieFilterMat
% modified MakeMovieFilterBD2.m

function [pn_CC, tag] = f_MakeMovieFilterSeq3x3_cube_GPU_nEncoder(pn_movie,varargin)
    %----------------------------------------------------------------------
    tag = '';
    SideEncoder = '';
    %default setting
    MovieXYresize = [];%2026_10_08
    cut_duration = 0.6;% default
    yn_flip_T = 'n';
    yn_invert_IM = 'n';
    Range_frame = [];%1:24;%2026_11_08
    keyword = '600ms';
    SelRank = {'A','S'};
    nWorkers_manual = -1;
    yn_batch_mode = 'n';
    %----------------------------------------------------------------------
    for ii = 1:nargin-1
        if strcmp(varargin{ii},'tag')
            tag = ['_' varargin{ii+1}];
        end
        if strcmp(varargin{ii},'cc_mode')
            cc_mode = varargin{ii+1};
        end
        if strcmp(varargin{ii},'nSection')
            nSection = varargin{ii+1};
            tag = [tag '_' num2str(nSection(1)) 'Grid'];
        end
        if strcmp(varargin{ii},'SideEncoder')
            SideEncoder = varargin{ii+1};
            tag = [tag '_' num2str(SideEncoder(1)) 'x' num2str(SideEncoder(2)) 'Pix'];
        end
        if strcmp(varargin{ii},'MovieXYresize')%2026_10_08
            MovieXYresize = varargin{ii+1};
            if ~isempty(MovieXYresize)
                tag = [tag '_MovRsz' num2str(MovieXYresize(1))];
            end
        end
        if strcmp(varargin{ii},'XYsizeFinal')%2026_10_08
            XYsizeFinal = varargin{ii+1};
        end
        if strcmp(varargin{ii},'sec_filter_frame')%2026_10_08
            sec_filter_frame = varargin{ii+1};
        end
        if strcmp(varargin{ii},'cut_duration')%2026_10_08
            cut_duration = varargin{ii+1};
        end
        if strcmp(varargin{ii},'NsubGrid')%2026_12_06
            NsubGrid = varargin{ii+1};
        end

        if strcmp(varargin{ii},'yn_flip_T')
            yn_flip_T = varargin{ii+1};
        end
        if strcmp(varargin{ii},'yn_invertIM')
            yn_invert_IM = varargin{ii+1};
        end
        if strcmp(varargin{ii},'yn_align_T')%2026.11.13
            yn_align_T = varargin{ii+1};
        end
        if strcmp(varargin{ii},'Range_frame')
            Range_frame = varargin{ii+1};
        end
        if strcmp(varargin{ii},'keyword')
            keyword = varargin{ii+1};
        end
        if strcmp(varargin{ii},'SelRank')
            SelRank = varargin{ii+1};
        end
        if strcmp(varargin{ii},'fn_full_RFMap')
            fn_full_RFMap = varargin{ii+1};
        end
        if strcmp(varargin{ii},'nWorkers_manual')
            nWorkers_manual = varargin{ii+1};
        end
        if strcmp(varargin{ii},'yn_batch_mode')
            yn_batch_mode = varargin{ii+1};
        end
    end
    %----------------------------------------------------------------------
    % Loading DataBase for making encoders

    if ~isempty(fn_full_RFMap)% load modeled encoders
        load(fn_full_RFMap,'DataBase');

        Range_str = '';
        if isfield(DataBase{1},'Range')
            Range = DataBase{1}.Range;% fields 'Side_range', 'Frame_range', 'Pole_range'
            if ~isempty(Range.Side_range)
                noteXY = [num2str(Range.Side_range(1)) '-' num2str(Range.Side_range(2))];
            else
                noteXY = '';
            end
            if ~isempty(Range.Frame_range)
                noteT = [num2str(Range.Frame_range(1)) '-' num2str(Range.Frame_range(2))];
            else
                noteT = '';
            end
            if ~isempty(Range.Pole_range)
                noteP = [num2str(Range.Pole_range(1)) '-' num2str(Range.Pole_range(2))];
            else
                noteP = '';
            end
    
            Range_str = ['LimXY', noteXY,'Fr',noteT, 'Pole', noteP];
            fprintf ('Range of XY, Frame, and Pole are %s\n',Range_str);
        end

        noteEncResz = '';
        if isfield(DataBase{1},'ResizeXT_ratio')
            noteEncResz = ['ReSc', '[' num2str(DataBase{1}.ResizeXT_ratio(1)),',', num2str(DataBase{1}.ResizeXT_ratio(2)) ']'];
            fprintf('Encoder is resized by XY=%d Fr=%d', DataBase{1}.ResizeXT_ratio(1), DataBase{1}.ResizeXT_ratio(2));
        end

        nFrame = size(DataBase{1}.input.RFMap,3);
        fprintf('nFrame of DataBase{1}.input.RFMap is %d\n',nFrame);


        if  yn_batch_mode == 'y'
            yn_autoset_Range_frame = [];
        elseif isempty(Range_frame)
            yn_autoset_Range_frame = input('Range_frame is not defined, then Set nFrame of DataBase{1}.input.RFMap frame as Range_frame y/n []=y','s');
        else
            yn_autoset_Range_frame = 'n';%2026_11_08
        end

        if isempty(yn_autoset_Range_frame)
            yn_autoset_Range_frame = 'y';
        end
        if (yn_autoset_Range_frame == 'y')
            Range_frame = 1:nFrame;
        end
        fprintf('Selected Range_frame is %d-%d\n',Range_frame(1),Range_frame(end));
    
        if isempty(strfind(DataBase{1}.datasetname, keyword))
            
            if yn_batch_mode == 'y'
                yn_clear_keyword = [];
            else
                yn_clear_keyword = input(['DataBase does not include keyword=' keyword ' change keyword to include it? y/n []=y' ],'s');
            end

            if isempty(yn_clear_keyword)
                yn_clear_keyword = 'y';
            end
            if yn_clear_keyword == 'y'
                keyword = DataBase{1}.datasetname;
            end
        end
        if ~isfield(DataBase{1}.input,'RF_black')
            fprintf('RF_black field is missing making from RFMap\n');
            DataBase{1}.input.RF_black = (abs(DataBase{1}.input.RFMap) - DataBase{1}.input.RFMap)/2;
        end
        if ~isfield(DataBase{1}.input,'RF_white')
            fprintf('RF_white field is missing making from RFMap\n');
            DataBase{1}.input.RF_white = (abs(DataBase{1}.input.RFMap) + DataBase{1}.input.RFMap)/2;
        end
    end

    if ~exist('DataBase','var')% load natural encoders
        try
            mfn = mfilename('fullpath');
            pn_DataBase_Dipole = fileparts(mfn);
            [fn_DataBase_Rank,pn_DataBase_Dipole] = uigetfile(pn_DataBase_Dipole,'\DataBase_Dipole_Rank.mat');
            fn_full_RFMap = [pn_DataBase_Dipole,'\' fn_DataBase_Rank];
            load(fn_full_RFMap);
        catch
            pn_DataBase_Dipole = '';
            fn_DataBase_Rank = 'DataBase_Dipole_Rank.mat';
            fn_full_RFMap = [pn_DataBase_Dipole,'\' fn_DataBase_Rank];
            load(fn_full_RFMap);
        end
    end
    %----------------------------------------------------------------------
    % Configuration
    if  yn_batch_mode == 'y'
        yn_skip_fig = 'y';
    else
        yn_skip_fig = input('skip making figs y/n []=y\n','s' );
    end
   
    if isempty(yn_skip_fig)
        yn_skip_fig = 'y';
    end
    
    [X, Y] = meshgrid(0:1/NsubGrid:(NsubGrid-1)/NsubGrid,0:1/NsubGrid:(NsubGrid-1)/NsubGrid);
    ListShift_norm = [X(:), Y(:)];
    
    y_margin = ceil(max(ListShift_norm(:,1)));
    x_margin = ceil(max(ListShift_norm(:,2)));
    
    fprintf('Step1: Loading RFMap to make movie filters\n');
    
    if yn_flip_T == 'y'% Use RF Map start from black
        tag = [tag, '_flip'];
        fprintf('flip_T\n');
    end
    if yn_invert_IM == 'y'
        tag = [tag, '_invert'];
        fprintf('_invert_IM\n');
    end
    
    offset_mode = 'e';%e:Time Offset adjusted each grids c:common for all grids
    tag = [tag '_' offset_mode];
    
    sel_movie = 'd';% differential movie(:,:,t+1) - movie(:,:,t);
    %----------------------------------------------------------------------
    % Extraction of encoders from DataBase

    MF = DataBase2Encoder(DataBase,'keyword',keyword,'SelRank',SelRank,'Range_frame',Range_frame,'yn_flip_T',yn_flip_T,'yn_invert_IM',yn_invert_IM);

    [MF, addtag] = select_encoder(MF,'fn_full_RFMap',fn_full_RFMap,'yn_batch_mode',yn_batch_mode);% select number of encoders
    tag = [tag, addtag];

    tag = [tag, '_Enc' Range_str];
    tag = [tag,'SzXY', num2str(size(MF.RFMap,1))];%Side pix of an encoder
    tag = [tag,'Fr', num2str(size(MF.RFMap,3))];%Frame# of an encoder
    tag = [tag, noteEncResz];

    %----------------------------------------------------------------------
    % Modification of encorder properties

    %2026.11.13
    if yn_align_T == 'y'% if ON peak exists after OFF peak in RF_black, x(-1)
        if contains(fn_full_RFMap,'DataBase_RFMap_b')
            selectWB = 'b';
        elseif contains(fn_full_RFMap,'DataBase_RFMap_w')
            selectWB = 'w';
        else
            selectWB = input('Which RF-center, type "b" or "w"?\n');
        end
        fprintf('Flipping Pix Int for RFs that do not follow ON-OFF or OFF-ON rule\n');
        fprintf('These RFs are %s-centered\n',selectWB);
        MF.RFMap = align_RF_t(MF.RFMap,selectWB);
        tag = [tag,'_alignT'];
    end
      
    nFilter = size(MF.RFMap,4);
    fprintf('N filteres are %d\n',nFilter);
    % fine OFF peak
    ListSumOFf = reshape(sum(sum(MF.RF_black,2),1),size(MF.RF_black,3),size(MF.RF_black,4));
    ListOFFPeak = max(ListSumOFf,[],1);
    % fine OFF peak
    ListSumON = reshape(sum(sum(MF.RF_white,2),1),size(MF.RF_white,3),size(MF.RF_white,4));
    ListONPeak = max(ListSumON,[],1);
    
    if MF.ListUsedEncoderID ~= 0
        try
            for id_filter = 1:nFilter
                ListOFFPeakFrame(id_filter) = find(ListSumOFf(:,id_filter)==ListOFFPeak(id_filter));
                ListONPeakFrame(id_filter) = find(ListSumON(:,id_filter)==ListONPeak(id_filter));
            end
        catch
            error('These encoder do not include both ON and OFF components. Remake Encoders by limiting ON-OFF interval < trimmed frame length of encoders\n');
        end
    else
        ListOFFPeakFrame(1) =size(MF.RFMap,3);%最後
        ListONPeakFrame(1) = 1;%最初
    end
    
    MF.OffFrame = max(mode(ListOFFPeakFrame));%??????????
    MF.OnFrame = max(mode(ListONPeakFrame));%??????????
    if yn_flip_T == 'y'
	    nFrame_after_ON = numel(Range_frame) - MF.OnFrame;
        nFrame_before_OFF = MF.OffFrame;
    else
        nFrame_after_OFF = numel(Range_frame) - MF.OffFrame;
        nFrame_before_ON = MF.OnFrame;
    end
    
    %----------------------------------------------------------------------
    %----------------------------------------------------------------------
    fprintf('Step2: Calculating Cross correlation from Movie.mat\n');
   
    InfoMovie.sec_filter_frame = sec_filter_frame;
    InfoMovie.cut_duration = cut_duration;
    InfoMovie.sel_movie = sel_movie;
    InfoMovie.offset_mode = offset_mode;
    InfoMovie.x_margin = x_margin;
    InfoMovie.y_margin = y_margin;
    InfoMovie.ListShift_norm = ListShift_norm;
    InfoEncoder.MF = MF;
    InfoEncoder.nSection = nSection;
    InfoEncoder.SideEncoder = [size(MF.RFMap,1), size(MF.RFMap,2)];%2026_11_08 simplify

    List_avi = dir(fullfile(pn_movie,'*.avi'));

    if yn_batch_mode == 'y'
        add_tag = [];
    else
        add_tag = input('any tag to add before timestamp? \n','s');
    end

    if ~isempty(add_tag)
        tag = [tag, '_' add_tag];   
    end

    timestamp = string(datetime('now','Format','MMdd_HHmm'));
    pn_CC = strcat(pn_movie, '\CC', tag, '_', timestamp);
    mkdir(pn_CC);
    [~, fn_RF] = fileparts(fn_full_RFMap);
    fn_target = strcat(pn_CC, '\', fn_RF, '.mat');
    copyfile(fn_full_RFMap, fn_target);

    % Comfirmation messages
    fprintf('side_rf is %d, encoder is square\n',InfoEncoder.SideEncoder(1));
    %----------------------------------------------------------------------
    % Par processing configuration
    out = evalc('feature(''numcores'')');
    tok = regexp(out,'(\d+)\s+physical cores','tokens','once');
    numPhysicalCores = str2double(tok{1});
    fprintf('CPU has %d physical cores\n',numPhysicalCores);
    delete(gcp('nocreate'));

    g = gpuDevice;
    fprintf('\n%s found\n',g.Name);
    vRAM_GB  = g.AvailableMemory/1024^3;
    fprintf('Available VRAM = %.2f GB\n', vRAM_GB);
    nWorkers = max(4,min(numPhysicalCores,floor(3.5*vRAM_GB/((XYsizeFinal(1)/200)^2))));
    fprintf('%d workers are available\n',nWorkers);
    if nWorkers_manual < 0
        nWorkers_manual = input('Manual set nWorkers, just enter = auto\n');
    else
        nWorkers_manual = [];
    end
    if ~isempty(nWorkers_manual)
        nWorkers = nWorkers_manual;
    end
    parpool(nWorkers);
    WaitMessage = parfor_wait(numel(List_avi), 'Waitbar', true);
    %----------------------------------------------------------------------
    parfor id_movie = 1:numel(List_avi)
        fprintf('%d:%s\n',id_movie,List_avi(id_movie).name);
        makeCC_GPU_file(List_avi(id_movie).name, pn_movie, pn_CC, InfoEncoder, InfoMovie, 'tag',tag,'MovieXYresize',MovieXYresize);% MovieXYresize 2026_10_08
        WaitMessage.Send;
    end
    WaitMessage.Destroy
    %----------------------------------------------------------------------
    %----------------------------------------------------------------------
end

