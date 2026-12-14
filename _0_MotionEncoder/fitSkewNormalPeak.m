function [peakX, alpha, X_mode, X_prc] = fitSkewNormalPeak(data)

    % Data
    data = data(:);
    data = data(isfinite(data));
    
    % Histogram
    %figure;
    histogram(data, 'Normalization', 'pdf');
    hold on;
    
    % Skew normal distribution PDF
    skewpdf = @(x, xi, omega, alpha) ...
        2/omega .* normpdf((x-xi)/omega) .* ...
        normcdf(alpha*(x-xi)/omega);
    
    % Negative log-likelihood
    nll = @(p) -sum(log(max( ...
        skewpdf(data, p(1), exp(p(2)), p(3)), realmin)));
    
    % Initial parameters
    p0 = [mean(data), log(std(data)), 0];
    
    % Fit
    options = optimset('Display', 'off');
    p = fminsearch(nll, p0, options);
    
    xi = p(1);
    omega = exp(p(2));
    alpha = p(3);
    
    % Fitted curve
    x = linspace(min(data), max(data), 1000);
    y = skewpdf(x, xi, omega, alpha);
    
    % Peak (mode)
    [~, idx] = max(y);
    peakX = fminbnd(@(x) -skewpdf(x, xi, omega, alpha), ...
                    min(data), max(data));
    peakY = skewpdf(peakX, xi, omega, alpha);
    
    % Overlay
    plot(x, y, 'r-', 'LineWidth', 1.5);
    plot(peakX, peakY, 'ko', 'MarkerFaceColor', 'k');
    text(peakX, peakY + 0.005, num2str(peakX));

    % mode
    X_mode = mode(data);
    plot(X_mode, 0, 'r*', 'LineWidth', 1);
    text(X_mode, 0.005, num2str(X_mode), 'Color','r');
    % prctile
    X_prc = prctile(data,[25 50 70]);
    for i = 1:length(X_prc)
        text(X_prc(i), 0, sprintf('%.2f', X_prc(i)), ...
            'Color', 'b', ...
            'Rotation', 90, ...
            'HorizontalAlignment', 'right', ...
            'VerticalAlignment', 'middle');
    end
    
    xlabel('Value');
    ylabel('Probability density');
    legend('Histogram', 'Skew normal fit', 'Peak');
    title(sprintf('Peak = %.4f', peakX));
    
    fprintf('Peak position = %.6f\n', peakX);
    fprintf('Skewness parameter alpha = %.4f\n', alpha);

end