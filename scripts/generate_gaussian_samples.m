
clc;
close all;

%% PROJECT PATHS

projectRoot = fileparts(fileparts(mfilename('fullpath')));

originalFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'original');

experimentFolder = fullfile(projectRoot, ...
    'experiments', 'strong_degradation', ...
    'gaussian_blur_noise');

outputFolder = fullfile(experimentFolder, 'degraded');
comparisonFolder = fullfile(experimentFolder, 'comparisons');

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

if ~isfolder(comparisonFolder)
    mkdir(comparisonFolder);
end

%% LOAD ORIGINAL IMAGES

imageFiles = dir(fullfile(originalFolder, '*.jpg'));

if isempty(imageFiles)
    imageFiles = dir(fullfile(originalFolder, '*.png'));
end

if isempty(imageFiles)
    error('No original images found.');
end

% Sort filenames for reproducibility
[~, sortIndex] = sort({imageFiles.name});
imageFiles = imageFiles(sortIndex);

% Use only the first three images for calibration
numSamples = min(3, length(imageFiles));

fprintf('Using %d original images.\n', numSamples);

%% DEGRADATION CONFIGURATIONS

levels = {'Mild', 'Moderate', 'Severe'};

blurSigma = [0.8, 1.5, 2.2];
noiseVariance = [0.001, 0.003, 0.006];

%% REPRODUCIBLE RANDOM NOISE

rng(42);

%% INITIALIZE MAPPING DATA

OriginalImage = strings(numSamples * 3, 1);
DegradedImage = strings(numSamples * 3, 1);
Level = strings(numSamples * 3, 1);

BlurSigma = zeros(numSamples * 3, 1);
NoiseVariance = zeros(numSamples * 3, 1);

row = 0;

%% PROCESS SAMPLE IMAGES

for imageIndex = 1:numSamples

    originalName = imageFiles(imageIndex).name;

    originalPath = fullfile(originalFolder, originalName);

    rgbImg = imread(originalPath);

    % Convert to grayscale
    if size(rgbImg, 3) == 3
        grayImg = rgb2gray(rgbImg);
    else
        grayImg = rgbImg;
    end

    grayImg = im2double(grayImg);

    fprintf('\nProcessing: %s\n', originalName);

    %% Create comparison figure

    fig = figure('Visible', 'off');

    tiledlayout(1, 4, 'Padding', 'compact');

    nexttile;
    imshow(grayImg);
    title('Original');

    %% Generate three degradation levels

    for levelIndex = 1:3

        sigma = blurSigma(levelIndex);
        variance = noiseVariance(levelIndex);

        % Gaussian blur
        blurredImg = imgaussfilt(grayImg, sigma);

        % Gaussian noise
        degradedImg = imnoise( ...
            blurredImg, 'gaussian', 0, variance);

        % Generate output filename
        [~, sourceStem, ~] = fileparts(originalName);

        outputName = sprintf('%s_%s.png', ...
            sourceStem, lower(levels{levelIndex}));

        outputPath = fullfile(outputFolder, outputName);

        % Save degraded image
        imwrite(degradedImg, outputPath);

        %% Add image to comparison figure

        nexttile;
        imshow(degradedImg);

        title(sprintf('%s\nSigma %.1f', ...
            levels{levelIndex}, sigma));

        %% Record mapping information

        row = row + 1;

        OriginalImage(row) = string(originalName);
        DegradedImage(row) = string(outputName);
        Level(row) = string(levels{levelIndex});

        BlurSigma(row) = sigma;
        NoiseVariance(row) = variance;

        fprintf('Generated: %s\n', outputName);

    end

    %% Save comparison figure

    comparisonName = sprintf('comparison_%02d.png', imageIndex);

    exportgraphics(fig, ...
        fullfile(comparisonFolder, comparisonName));

    close(fig);

end

%% SAVE EXPERIMENT MAPPING

mapping = table( ...
    OriginalImage, ...
    DegradedImage, ...
    Level, ...
    BlurSigma, ...
    NoiseVariance);

writetable(mapping, ...
    fullfile(experimentFolder, 'mapping.csv'));

%% COMPLETION

fprintf('\n========================================\n');
fprintf('GAUSSIAN DEGRADATION EXPERIMENT FINISHED\n');
fprintf('Original images used: %d\n', numSamples);
fprintf('Degraded images generated: %d\n', row);
fprintf('Output folder: %s\n', outputFolder);
fprintf('========================================\n');
