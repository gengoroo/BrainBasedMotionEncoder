%% ============================================================
% Fluorescence AVI Quality Control
% Contrast + CNR
% MATLAB R2024a
%% ============================================================

clearvars;

%% ============================================================
fn_m = mfilename('fullpath');
[pn_m, fn_m] = fileparts(fn_m);
pn_def = [];
if exist([pn_m '\datapath.mat'],'file')
    load([pn_m '\datapath.mat']);
end

try
    path = uigetdir(pn_def, 'select parentFolder');
catch
    path = uigetdir('', 'select parentFolder');
end

pn_def = path;
save([pn_m '\datapath.mat'],'pn_def');
%% ============================================================

%% Settings

parentFolder = pn_def;

sampleFrames = 20;

% Threshold relative to median
thresholdRatioContrast = 0.3;   % Lower threshold
thresholdRatioContrastHigh = 2.0;  % Upper threshold
thresholdRatioCNR = 0.3;

% Exclusion condition
% 'AND': Both Contrast and CNR must be low
% 'OR' : Either Contrast or CNR is low
%excludeMode = 'AND';
excludeMode = 'OR';

% false: Analyze only
% true : Move excluded AVI files
%moveFiles = false;
moveFiles = true;

yn_exclude_high_contrast = input('Exclude high contrast, too y/n, just enter = n\n','s');
if isempty(yn_exclude_high_contrast)
    yn_exclude_high_contrast = 'n';
end

%% ============================================================
% Find AVI files
%% ============================================================

files = dir(fullfile(parentFolder, '**', '*.avi'));

paths = string(fullfile({files.folder}, {files.name}));

% Ignore AVI files already in exclude folders
isExcluded = contains(paths, filesep + "exclude" + filesep, ...
    'IgnoreCase', true);

files = files(~isExcluded);

nFiles = numel(files);

if nFiles == 0
    error('No AVI files found.');
end

fprintf('Found %d AVI files.\n', nFiles);


%% ============================================================
% Initialize variables
%% ============================================================

filePaths = strings(nFiles, 1);

contrast = nan(nFiles, 1);
CNR = nan(nFiles, 1);

background = nan(nFiles, 1);
backgroundNoise = nan(nFiles, 1);
signal = nan(nFiles, 1);


%% ============================================================
% Analyze AVI files
%% ============================================================

for k = 1:nFiles

    filePaths(k) = fullfile(files(k).folder, files(k).name);

    fprintf('[%d/%d] %s\n', k, nFiles, files(k).name);

    try

        v = VideoReader(filePaths(k));

        nFrames = max(1, floor(v.Duration * v.FrameRate));

        frameIdx = unique(round(linspace(1, nFrames, ...
            min(sampleFrames, nFrames))));

        nSample = numel(frameIdx);

        C = nan(nSample, 1);
        B = nan(nSample, 1);
        S = nan(nSample, 1);
        N = nan(nSample, 1);
        R = nan(nSample, 1);


        %% Analyze sampled frames

        for j = 1:nSample

            frame = read(v, frameIdx(j));

            % Convert RGB to grayscale if necessary
            if size(frame, 3) == 3
                frame = rgb2gray(frame);
            end

            I = double(frame);

            %% Background estimation

            % Bottom 50% intensity pixels
            P50 = prctile(I(:), 50);

            bgPixels = I(I <= P50);

            % Background mean
            B(j) = mean(bgPixels);

            % Background noise (SD)
            N(j) = std(bgPixels);


            %% Fluorescence signal

            % Bright fluorescence intensity
            S(j) = prctile(I(:), 99.5);


            %% Contrast

            C(j) = S(j) - B(j);


            %% CNR

            if N(j) > 0

                R(j) = C(j) / N(j);

            end

        end


        %% Average across frames

        contrast(k) = mean(C, 'omitnan');

        CNR(k) = mean(R, 'omitnan');

        background(k) = mean(B, 'omitnan');

        backgroundNoise(k) = mean(N, 'omitnan');

        signal(k) = mean(S, 'omitnan');

        clear v;


    catch ME

        warning('Failed: %s\n%s', ...
            filePaths(k), ME.message);

    end

end


%% ============================================================
% Determine thresholds
%% ============================================================

validContrast = isfinite(contrast);
validCNR = isfinite(CNR);

if ~any(validContrast) || ~any(validCNR)
    error('No valid Contrast or CNR measurements.');
end

% Median-based thresholds

medianContrast = median(contrast(validContrast));

medianCNR = median(CNR(validCNR));

thresholdContrast = medianContrast * thresholdRatioContrast;
thresholdContrastHigh = medianContrast * thresholdRatioContrastHigh;

thresholdCNR = medianCNR * thresholdRatioCNR;


%% ============================================================
% Detect low-quality AVI files
%% ============================================================

lowContrast = validContrast & ...
    contrast < thresholdContrast;

% Excessively high contrast
highContrast = validContrast & ...
    contrast > thresholdContrastHigh;

lowCNR = validCNR & ...
    CNR < thresholdCNR;


switch upper(excludeMode)

    case 'AND'

        exclude = lowContrast & lowCNR;

        if yn_exclude_high_contrast == 'y'
            exclude = (lowContrast & lowCNR) | highContrast;
        end

    case 'OR'

        exclude = lowContrast | lowCNR;

        if yn_exclude_high_contrast == 'y'
            exclude = lowContrast | lowCNR | highContrast;
        end

    otherwise

        error('Invalid excludeMode.');

end


%% ============================================================
% Display results
%% ============================================================

fprintf('\n====================================\n');

fprintf('Total AVI files       : %d\n', nFiles);

fprintf('Median Contrast       : %.3f\n', medianContrast);
fprintf('Median CNR            : %.3f\n', medianCNR);

fprintf('Contrast threshold    : %.3f\n', thresholdContrast);
fprintf('CNR threshold         : %.3f\n', thresholdCNR);

fprintf('Low Contrast files    : %d\n', nnz(lowContrast));
fprintf('Low CNR files         : %d\n', nnz(lowCNR));

fprintf('Excluded files        : %d\n', nnz(exclude));

fprintf('====================================\n');


%% ============================================================
% Save results to CSV
%% ============================================================

T = table( ...
    filePaths, ...
    contrast, ...
    CNR, ...
    background, ...
    backgroundNoise, ...
    signal, ...
    lowContrast, ...
    lowCNR, ...
    exclude, ...
    'VariableNames', { ...
    'File', ...
    'Contrast', ...
    'CNR', ...
    'Background', ...
    'BackgroundNoise', ...
    'Signal', ...
    'LowContrast', ...
    'LowCNR', ...
    'Exclude'});

T = sortrows(T, 'CNR');
T.HighContrast = highContrast;

csvFile = fullfile(parentFolder, ...
    'Fluorescence_Quality_Control.csv');

writetable(T, csvFile);


%% ============================================================
% Plot Contrast and CNR distributions
%% ============================================================

h = figure('Color', 'w');

subplot(1, 3, 1);

histogram(contrast(validContrast), 30);

hold on;

xline(thresholdContrast, 'r', 'LineWidth', 2);
xline(thresholdContrastHigh, 'm', 'LineWidth', 2);

xlabel('Contrast');
ylabel('Number of AVI files');
title('Contrast Distribution');


subplot(1, 3, 2);

histogram(CNR(validCNR), 30);

hold on;

xline(thresholdCNR, 'r', 'LineWidth', 2);

xlabel('CNR');
ylabel('Number of AVI files');
title('CNR Distribution');


subplot(1, 3, 3);

scatter(contrast(~exclude & validContrast & validCNR), ...
    CNR(~exclude & validContrast & validCNR), ...
    25, 'b', 'filled');

hold on;

scatter(contrast(exclude), CNR(exclude), ...
    40, 'r', 'filled');

xline(thresholdContrast, 'k--');
yline(thresholdCNR, 'k--');

xlabel('Contrast');
ylabel('CNR');

title('Contrast vs CNR');

legend({'Included', 'Excluded'}, ...
    'Location', 'best');

grid on;

saveas(h, [parentFolder '\QC_graph.fig'],'fig')
%% ============================================================
% Move excluded AVI files
%% ============================================================

clear v;

if moveFiles

    idx = find(exclude);

    for k = idx(:)'

        src = char(filePaths(k));

        [folder, name, ext] = fileparts(src);

        destFolder = fullfile(folder, 'exclude');

        if ~isfolder(destFolder)
            mkdir(destFolder);
        end

        dest = fullfile(destFolder, [name ext]);

        fprintf('\nMoving: %s\n', src);

        if ~isfile(src)
            warning('Source file does not exist.');
            continue
        end

        if isfile(dest)
            warning('Destination already exists: %s', dest);
            continue
        end

        [status, msg, msgID] = movefile(src, dest);

        if status
            fprintf('SUCCESS: %s\n', dest);
        else
            fprintf(2, 'FAILED: %s\n', msg);
            fprintf(2, 'Error ID: %s\n', msgID);
        end

    end

end

idx = find(exclude);

for k = idx(:)'

    src = char(filePaths(k));

    [folder, name, ext] = fileparts(src);

    dest = fullfile(folder, 'exclude', [name ext]);

    fprintf('%s | Source: %d | Destination: %d\n', ...
        name, isfile(src), isfile(dest));

end

fprintf('\nAnalysis completed.\n');