%Filter_by_nFrames
clear;
%% Settings
parentFolder = uigetdir('','Select AVI parent folder');
minFrames = input('Type minimal frame# to filter\n');  % 最小フレーム数

%% Find all AVI files
files = dir(fullfile(parentFolder, '**', '*.avi'));

nMovedToMain = 0;
nMovedToExclude = 0;
nSkipped = 0;

%% Process files
for k = 1:numel(files)

    fileName = files(k).name;
    sourceFolder = files(k).folder;
    sourcePath = fullfile(sourceFolder, fileName);

    % Extract frame count from filename
    % Example: Sample[x200_t102].avi
    tokens = regexp(fileName, ...
        '\[x\d+_t(\d+)\]\.avi$', ...
        'tokens', 'once', 'ignorecase');

    if isempty(tokens)
        fprintf('No frame tag: %s\n', fileName);
        nSkipped = nSkipped + 1;
        continue;
    end

    nFrames = str2double(tokens{1});

    %% Determine main folder
    [~, folderName] = fileparts(sourceFolder);

    if strcmpi(folderName, 'exclude_lessframes')

        % File currently in exclude_lessframes
        mainFolder = fileparts(sourceFolder);

    else

        % File currently in main subfolder
        mainFolder = sourceFolder;

    end

    excludeFolder = fullfile(mainFolder, 'exclude_lessframes');

    %% Determine destination
    if nFrames >= minFrames

        destinationFolder = mainFolder;

    else

        destinationFolder = excludeFolder;

    end

    %% Skip if already in correct folder
    if strcmpi(sourceFolder, destinationFolder)
        continue;
    end

    %% Create exclude folder if needed
    if ~isfolder(destinationFolder)
        mkdir(destinationFolder);
    end

    destinationPath = fullfile(destinationFolder, fileName);

    %% Prevent overwriting
    if isfile(destinationPath)
        fprintf('Already exists: %s\n', destinationPath);
        nSkipped = nSkipped + 1;
        continue;
    end

    %% Move file
    [status, msg] = movefile(sourcePath, destinationPath);

    if status

        if nFrames >= minFrames
            nMovedToMain = nMovedToMain + 1;
            fprintf('MAIN (%d): %s\n', nFrames, fileName);
        else
            nMovedToExclude = nMovedToExclude + 1;
            fprintf('EXCLUDE (%d): %s\n', nFrames, fileName);
        end

    else
        warning('Failed: %s\n%s', sourcePath, msg);
        nSkipped = nSkipped + 1;
    end

end

%% Summary
fprintf('\n===== Summary =====\n');
fprintf('Minimum frames : %d\n', minFrames);
fprintf('Moved to main  : %d\n', nMovedToMain);
fprintf('Moved to exclude : %d\n', nMovedToExclude);
fprintf('Skipped        : %d\n', nSkipped);
fprintf('===================\n');