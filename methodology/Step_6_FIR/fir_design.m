
%% Project paths

% Script location:
% methodology/Step_6_FIR/fir_design.m

projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

%% Load current image data

analysisFile = fullfile(dataFolder, ...
    [sourceStem '_analysis_data.mat']);

if ~isfile(analysisFile)
    error('Analysis data not found for %s', sourceName);
end

load(analysisFile, 'grayImg');

fprintf('FIR filter design: %s\n', sourceName);

%% FIR filter specifications

order = 20;
cutoff = 0.25;

%% Design low-pass FIR filter

hLow = fir1(order, cutoff, 'low', hamming(order+1));

%% Design high-pass FIR filter

hHigh = fir1(order, cutoff, 'high', hamming(order+1));

%% Frequency response

[Hlow, w] = freqz(hLow, 1, 512);
[Hhigh, ~] = freqz(hHigh, 1, 512);

%% Apply separable low-pass filtering to image

lowpassImg = conv2(grayImg, hLow, 'same');

lowpassImg = conv2(lowpassImg, hLow', 'same');

lowpassImg = min(max(lowpassImg, 0), 1);

%% Display filter responses

if showFigures

    figure('Name', 'Step 6 - FIR Design');

    subplot(2,2,1);
    plot(w/pi, abs(Hlow));
    title('Low-pass FIR Response');
    xlabel('Normalized Frequency');
    ylabel('Magnitude');
    grid on;

    subplot(2,2,2);
    plot(w/pi, abs(Hhigh));
    title('High-pass FIR Response');
    xlabel('Normalized Frequency');
    ylabel('Magnitude');
    grid on;

    subplot(2,2,3);
    stem(0:order, hLow, 'filled');
    title('Low-pass FIR Impulse Response');
    xlabel('Sample');
    ylabel('Amplitude');
    grid on;

    subplot(2,2,4);
    stem(0:order, hHigh, 'filled');
    title('High-pass FIR Impulse Response');
    xlabel('Sample');
    ylabel('Amplitude');
    grid on;

    figure('Name', 'FIR Image Filtering');

    subplot(1,2,1);
    imshow(grayImg);
    title('Input Image');

    subplot(1,2,2);
    imshow(lowpassImg);
    title('FIR Low-pass Output');

end

%% Save filter data

save(fullfile(dataFolder, ...
    [sourceStem '_fir_data.mat']), ...
    'hLow', 'hHigh', 'Hlow', 'Hhigh', ...
    'w', 'lowpassImg', 'order', 'cutoff', ...
    'sourceName', 'sourceStem');

disp('Step 6 completed.');
