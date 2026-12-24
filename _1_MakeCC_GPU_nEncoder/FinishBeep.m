function FinishBeep(varargin)
    nStep = 8;
    for ii = 1:nargin
        if strcmp(varargin{ii},'nStep')
            nStep = varargin{ii+1};
        end
    end
    nStep = min(nStep, 8);

    % ドレミファソラシド
    fs = 44100;
    dur = 0.25;
    freq = [262 294 330 349 392 440 494 523];
    freq = freq(1:nStep);
    
    y = [];
    for f = freq
        t = 0:1/fs:dur;
        y = [y 0.5*sin(2*pi*f*t)];
    end
    
    sound(y, fs);
end