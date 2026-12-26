parentFolder = uigetdir('','Select AVI grand parent folder');

% ひ孫フォルダ（4階層目）のWT*を検索
folders = dir(fullfile(parentFolder, '*', '*', 'WT*'));
folders = folders([folders.isdir]);

% WTgroupを除外
folders = folders(~strcmp({folders.name}, 'WTgroup'));

for i = 1:numel(folders)

    srcFolder = fullfile(folders(i).folder, folders(i).name);
    destFolder = fullfile(folders(i).folder, 'WTgroup');

    if ~exist(destFolder, 'dir')
        mkdir(destFolder);
    end

    % WTフォルダ内のファイル・フォルダ
    items = dir(srcFolder);
    items = items(~ismember({items.name}, {'.', '..'}));

    for j = 1:numel(items)

        src = fullfile(srcFolder, items(j).name);
        dst = fullfile(destFolder, items(j).name);

        % 同名ファイルの上書きを防止
        if exist(dst, 'file') || exist(dst, 'dir')
            warning('Already exists: %s', dst);
            continue;
        end

        movefile(src, dst);

    end

    % 空になった元フォルダを削除
    remaining = dir(srcFolder);
    remaining = remaining(~ismember({remaining.name}, {'.', '..'}));

    if isempty(remaining)
        rmdir(srcFolder);
    end

end