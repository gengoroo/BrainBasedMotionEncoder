function [fn_full_RFMap, nSection] = adjust_Enc(fn_full_RFMap, DataBase, SideEncoder_resize, MovieXYsizeFinal, yn_TrimRF)

    RF_size = size(DataBase{1}.input.RFMap,1,2);
    fprintf('RFMap size is [%d, %d]\n', RF_size(1), RF_size(2)); 
    fprintf('This encoders have %d frames\n', size(DataBase{1}.input.RFMap,3)); 

    if ~isempty(SideEncoder_resize)
        RF_size = [SideEncoder_resize(1),SideEncoder_resize(2)];
        DataBase{1,1}.input.RFMap = imresize(DataBase{1,1}.input.RFMap,[SideEncoder_resize(1),SideEncoder_resize(2)]);
        fn_full_RFMap = [fn_full_RFMap(1:end-4), '_resize' num2str(SideEncoder_resize(1)) '.mat']; %fn_full_RFMap update
        save(fn_full_RFMap,'DataBase');
    end

    if yn_TrimRF == 'y'% Trim Encoder to fit Movie
        %2026_10_31 major update
        d1 = find(rem(MovieXYsizeFinal(1),1:MovieXYsizeFinal(1))==0); %縦pixの約数
        idx1 = d1 <= RF_size(1);% Size_movie(1)以下の約数  
        SideEncoder_trim(1) = max(d1(idx1));  %;%エンコーダのtrim後縦pix
        d2 = find(rem(MovieXYsizeFinal(2),1:MovieXYsizeFinal(2))==0); %縦pixの約数
        idx2 = d2 <= RF_size(2);% Size_movie(1)以下の約数  
        SideEncoder_trim(2) = max(d2(idx2));  %;%エンコーダのtrim後縦pix

        fprintf('RFMap size needs to be trimmed to [%d, %d]\n',SideEncoder_trim(1),SideEncoder_trim(2)); 
        if SideEncoder_trim(1) ~= SideEncoder_trim(2)
            error('Encoder must be square, Remake square encoder and trim movies instead!');
        end
        nSection_best = [MovieXYsizeFinal(1)/SideEncoder_trim(1), MovieXYsizeFinal(2)/SideEncoder_trim(2)];
        fprintf('nSection of movies for resized artRF are size movie/RF = [%d, %d]\n', nSection_best(1), nSection_best(2));

        fprintf('Trim RFs and remake DataBase_RFMap**.mat as DataBase_RFMap**_trim.mat\n');
        void = input('Type enter to proceed\n');
        DataBase{1,1}.input.RFMap = DataBase{1,1}.input.RFMap(1:SideEncoder_trim(1),1:SideEncoder_trim(2),:,:);
        fn_full_RFMap = [fn_full_RFMap(1:end-4), '_trim.mat']; %fn_full_RFMap update
        save(fn_full_RFMap,'DataBase');

        SideEncoder_input = SideEncoder_trim;
        nSection = nSection_best;
    else% Trim movie to fit Encoder
        nSection_best = floor([MovieXYsizeFinal(1)/RF_size(1), MovieXYsizeFinal(2)/RF_size(2)]);
        SideEncoder_input = input(['Type RFMap size pix [ ,  ]  []= ' num2str(RF_size(1:2)) '\n']);
        if isempty(SideEncoder_input)
            SideEncoder_input = RF_size;
        end
        nSection = floor(MovieXYsizeFinal(1:2)./SideEncoder_input);
    end
end