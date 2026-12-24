%% Settings
folder_ch1 = uigetdir('','Select Ch1 folder');
folder_ch2 = uigetdir('','Select Ch2 folder');
folder_out = [folder_ch1, '_RGB'];

%% Find TIFF files recursively
files = [dir(fullfile(folder_ch1, '**', '*.tif')); ...
         dir(fullfile(folder_ch1, '**', '*.tiff'))];

fprintf('Found %d TIFF files\n', numel(files));

nSaved = 0;
nMissing = 0;
nSkipped = 0;

for i = 1:numel(files)

    name1 = files(i).name;

    if 1==2
    %% Check ch1 tag
    if ~contains(name1, 'ch1', 'IgnoreCase', true)
        nSkipped = nSkipped + 1;
        continue
    end
    end

    %% Relative path
    folder1 = files(i).folder;

    relativePath = extractAfter( ...
        string(folder1), string(folder_ch1));

    relativePath = strip(relativePath, 'left', filesep);

    %% Find corresponding ch2 file
    %name2 = regexprep(name1, 'ch1', 'ch2', 'ignorecase');
    name2 = name1;

    path1 = fullfile(folder1, name1);
    path2 = fullfile(folder_ch2, relativePath, name2);

    if ~isfile(path2)
        fprintf('Missing: %s\n', path2);
        nMissing = nMissing + 1;
        continue
    end

    %% Read images
    R = imread(path1);
    G = imread(path2);

    if ~isequal(size(R), size(G))
        warning('Size mismatch: %s', name1);
        nSkipped = nSkipped + 1;
        continue
    end

    if ~strcmp(class(R), class(G))
        warning('Data type mismatch: %s', name1);
        nSkipped = nSkipped + 1;
        continue
    end

    %% Create RGB
    RGB = cat(3, R, G, zeros(size(R), 'like', R));

    %% Output folder
    saveFolder = fullfile(folder_out, relativePath);

    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    %% Output filename
    outputName = regexprep(name1, 'ch1', 'RGB', 'ignorecase');

    %% Save TIFF
    imwrite(RGB, fullfile(saveFolder, outputName), ...
        'tif', 'Compression', 'none');

    nSaved = nSaved + 1;

    fprintf('Saved (%d): %s\n', nSaved, outputName);

end

%% Summary
fprintf('\n===== Summary =====\n');
fprintf('TIFF files found : %d\n', numel(files));
fprintf('RGB files saved  : %d\n', nSaved);
fprintf('Missing ch2      : %d\n', nMissing);
fprintf('Skipped          : %d\n', nSkipped);