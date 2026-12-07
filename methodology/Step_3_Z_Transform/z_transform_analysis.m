
%% Project paths

% Script location:
% methodology/Step_3_Z_Transform/z_transform_analysis.m

projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

%% Load current image's LTI data

ltiFile = fullfile(dataFolder, ...
    [sourceStem '_lti_data.mat']);

if ~isfile(ltiFile)
    error('LTI data not found: %s', ltiFile);
end

load(ltiFile, 'h', 'sourceName', 'sourceStem');

fprintf('Z-transform analysis: %s\n', sourceName);

%% Transfer function coefficients

b = h;
a = 1;

fprintf('Transfer function:\n');
fprintf('H(z) = 0.25 + 0.5z^(-1) + 0.25z^(-2)\n');

%% Calculate zeros and poles

zeros_H = roots(b);
poles_H = roots(a);

disp('Zeros:');
disp(zeros_H);

disp('Poles from the reduced denominator:');
disp(poles_H);

%% Frequency response

[H, w] = freqz(b, a, 512);

magnitude = abs(H);
phase = angle(H);

%% Display results

if showFigures

    figure('Name', 'Step 3 - Z Transform Analysis');

    subplot(2,2,1);
    plot(w/pi, magnitude);
    title('Magnitude Response');
    xlabel('Normalized Frequency');
    ylabel('|H(e^{j\omega})|');
    grid on;

    subplot(2,2,2);
    plot(w/pi, 20*log10(magnitude + eps));
    title('Magnitude Response in dB');
    xlabel('Normalized Frequency');
    ylabel('Magnitude (dB)');
    grid on;

    subplot(2,2,3);
    plot(w/pi, phase);
    title('Phase Response');
    xlabel('Normalized Frequency');
    ylabel('Phase (radians)');
    grid on;

    subplot(2,2,4);
    zplane(b, a);
    title('Pole-Zero Plot');

end

%% Save Z-transform analysis data

save(fullfile(dataFolder, ...
    [sourceStem '_z_transform_data.mat']), ...
    'b', 'a', 'zeros_H', 'poles_H', ...
    'H', 'w', 'magnitude', 'phase', ...
    'sourceName', 'sourceStem');

disp('Step 3 completed.');
