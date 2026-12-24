function pn_export_3Ch = reorganoize_output_im(pn_crop2, pn_CC, pn_label,selector, tag)
    %fprintf('\nReorganizing the exported CC image files\n');
    %selector = input('1: XYT 2: XY3Ch x 3 files  3: XY1Ch x 9 files 4: XY1Ch in 3x3 grid bigimage  []=3 \n');

    pn_export_3Ch = [fileparts(pn_crop2) ,'\TrainData', tag];
    mkdir(pn_export_3Ch);

    List3Ch = dir(fullfile(pn_CC,'*_3ChStack'));

    out = evalc('feature(''numcores'')');
    tok = regexp(out,'(\d+)\s+physical cores','tokens','once');
    numPhysicalCores = str2double(tok{1});
    fprintf('CPU has %d physical cores\n',numPhysicalCores);
    
    delete(gcp('nocreate'));
    parpool(numPhysicalCores);
    WaitMessage = parfor_wait(numel(List3Ch), 'Waitbar', true);
    parfor id_3Ch = 1:numel(List3Ch)%2026.12.10=>2026.12.20
        pn_3ch = [List3Ch(id_3Ch).folder '\' List3Ch(id_3Ch).name];
        fprintf('Reorganizing %s\n',List3Ch(id_3Ch).name);
        pn_output{id_3Ch} = f_TiffStackChanger(pn_3ch,'pn_label',pn_label,'pn_export_3Ch',pn_export_3Ch,'selector',selector);
        WaitMessage.Send;
    end
    WaitMessage.Destroy

    parent_pn_output = fileparts(pn_output{1});%2026.12.7
    ListPn = dir(fullfile(parent_pn_output,'CC_var*'));
    for ii = 1:numel(ListPn)
        copyfilewithtag_CC([ListPn(ii).folder '\' ListPn(ii).name]);
    end
end
