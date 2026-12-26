% 親フォルダを指定
clear;
parentFolder = uigetdir('','Select AVI parent folder');

% サブフォルダを含むすべてのAVIファイルを取得
files = dir(fullfile(parentFolder, '**', '*.avi'));

for k = 1:numel(files)

    filePath = fullfile(files(k).folder, files(k).name);

    try
        % AVI情報を取得
        v = VideoReader(filePath);

        % 1次元のサイズ（高さ）
        x = v.Height;

        % 3次元のサイズ（フレーム数）
        t = floor(v.Duration * v.FrameRate);

        % 元のファイル名と拡張子
        [~, name, ext] = fileparts(files(k).name);

        % 既存の_x数字_t数字を除去（再実行対策）
        name = regexprep(name, 'x\d+_t\d+$', '');

        % 新しいファイル名
        newName = sprintf('%s[x%d_t%d]%s', name, x, t, ext);

        % リネーム
        %movefile(filePath, fullfile(files(k).folder, newName));
        % VideoReaderを解放
        clear v
        
        % 新しいファイルのフルパス
        newPath = fullfile(files(k).folder, newName);
        
        % 同じ名前のファイルが存在する場合はスキップ
        if isfile(newPath)
            fprintf('Already exists: %s\n', newName);
            continue;
        end
        
        % リネーム
        [status, msg] = movefile(filePath, newPath);
        
        if ~status
            warning('Rename failed: %s\n%s', filePath, msg);
        end

        fprintf('%s -> %s\n', files(k).name, newName);

    catch ME
        warning('Failed: %s\n%s', filePath, ME.message);
    end
end

disp('Completed!');
