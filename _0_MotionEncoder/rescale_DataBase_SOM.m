function DataBase_SOM_rescale = rescale_DataBase_SOM(DataBase_SOM, List_selectWB, ResizeXT_ratio)
    % rescale DataBase_SOM, ResizeXT_ratio can be multiple values
    id_data_som = 1;

    if isempty(ResizeXT_ratio)
        DataBase_SOM_rescale = DataBase_SOM;
    else

        DataBase_SOM_rescale = repmat(DataBase_SOM,1,size(ResizeXT_ratio,1));%一旦コピー
        for id_wb = 1:numel(List_selectWB)
            selectWB = List_selectWB{id_wb}; 
                for ii = 1:numel(DataBase_SOM_rescale)
                    id_stack = ceil(ii/numel(DataBase_SOM));
                    id_rem = rem(ii,numel(DataBase_SOM));
                    if id_rem == 0
                        id_rem = numel(DataBase_SOM);
                    end
                    DataBase_SOM_rescale(ii).(selectWB).ResizeXT_ratio = ResizeXT_ratio(id_stack,:);%縮尺記録

                    mat4_som = DataBase_SOM(id_rem).(selectWB).MOV_som{id_data_som};
                    clear mat4_som_resize;
                    SizeXYZW = size(mat4_som);
                    SizeXYZ = SizeXYZW(1:3);
                    newSizeXYZ = round(SizeXYZ.*[ResizeXT_ratio(id_stack,1),ResizeXT_ratio(id_stack,1),ResizeXT_ratio(id_stack,2)]);
                    if ResizeXT_ratio(id_stack,2) == 1
                        mat4_som_resize = imresize(mat4_som, ResizeXT_ratio(id_stack,1));
                    else
                        for id_slice = 1:size(mat4_som,4)
                            mat4_som_resize(:,:,:,id_slice) = imresize3(mat4_som(:,:,:,id_slice), [newSizeXYZ(1), newSizeXYZ(2), newSizeXYZ(3)],'linear');
                        end
                    end
                    DataBase_SOM_rescale(ii).(selectWB).MOV_som{id_data_som} = mat4_som_resize;
                    
                    mat4_adjust = DataBase_SOM(id_rem).(selectWB).MOV_adjust{id_data_som};
                    clear mat4_adjust_resize;
                    SizeXYZW = size(mat4_adjust);
                    SizeXYZ = SizeXYZW(1:3);
                    newSizeXYZ = round(SizeXYZ.*[ResizeXT_ratio(id_stack,1),ResizeXT_ratio(id_stack,1),ResizeXT_ratio(id_stack,2)]);
                    if ResizeXT_ratio(id_stack,2) == 1
                        mat4_adjust_resize = imresize(mat4_adjust,ResizeXT_ratio(id_stack,1));
                    else
                        for id_slice = 1:size(mat4_adjust,4)
                            mat4_adjust_resize(:,:,:,id_slice) = imresize3(mat4_adjust(:,:,:,id_slice), [newSizeXYZ(1), newSizeXYZ(2), newSizeXYZ(3)],'linear');
                        end
                    end
                    DataBase_SOM_rescale(ii).(selectWB).MOV_adjust{id_data_som} = mat4_adjust_resize;
                    
                    mov = DataBase_SOM_rescale(ii).(selectWB).MOV_adjust{id_data_som};
                    DataBase_SOM_rescale(ii).(selectWB).SideEncoder = [size(mov,1), size(mov,2)];%サイズ測定
                    DataBase_SOM_rescale(ii).(selectWB).FrameEncoder = size(mov,3);%長さ測定
                end
        end

    end

end