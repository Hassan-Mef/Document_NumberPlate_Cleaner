
clc;
close all;

%% PROJECT PATHS

projectRoot = fileparts(fileparts(mfilename('fullpath')));

originalFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'plate_crops', 'original');

experimentFolder = fullfile(projectRoot, ...
    'experiments', 'strong_degradation', ...
    'gaussian_blur_noise', 'plate_only');

outputFolder = fullfile(experimentFolder, 'degraded');
comparisonFolder = fullfile(experimentFolder, 'comparisons');

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

if ~isfolder(comparisonFolder)
    mkdir(comparisonFolder);
end

%% FIND CROPPED PLATE IMAGES

imageFiles = dir(fullfile(originalFolder, '*.png'));

if isempty(imageFiles)
    error('No cropped plate images found.');
end

[~, sortIndex] = sort({imageFiles.name});
imageFiles = imageFiles(sortIndex);

numAvailable = length(imageFiles);

fprintf('Available cropped plates: %d\n', numAvailable);

%% SELECT FIVE REPRESENTATIVE IMAGES

numSamples = numAvailable;
sampleIndices = 1:numAvailable;



selectedFiles = imageFiles(sampleIndices);

fprintf('Selected %d images for calibration.\n', numSamples);

%% DEGRADATION PARAMETERS

levels = {'Mild', 'Moderate', 'Severe'};

blurSigma = [0.6, 1.2, 2.0];
noiseVariance = [0.0008, 0.002, 0.0045];

randomSeed = 42;

rng(randomSeed);

%% INITIALIZE MAPPING DATA

totalSamples = numSamples * length(levels);

OriginalImage = strings(totalSamples, 1);
DegradedImage = strings(totalSamples, 1);
Level = strings(totalSamples, 1);

BlurSigma = zeros(totalSamples, 1);
NoiseVariance = zeros(totalSamples, 1);
RandomSeed = repmat(randomSeed, totalSamples, 1);

row = 0;

%% PROCESS SELECTED PLATES

for imageIndex = 1:numSamples

    originalName = selectedFiles(imageIndex).name;

    originalPath = fullfile(originalFolder, originalName);

    plateImg = imread(originalPath);

    % Convert to grayscale
    if size(plateImg, 3) == 3
        plateImg = rgb2gray(plateImg);
    end

    plateImg = im2double(plateImg);

    fprintf('\nProcessing plate %d/%d: %s\n', ...
        imageIndex, numSamples, originalName);

    %% CREATE COMPARISON FIGURE

    fig = figure('Visible', 'off');

    tiledlayout(1, 4, 'Padding', 'compact');

    nexttile;
    imshow(plateImg);
    title('Original');

    %% GENERATE THREE DEGRADATION LEVELS

    for levelIndex = 1:3

        sigma = blurSigma(levelIndex);
        variance = noiseVariance(levelIndex);

        % Apply Gaussian blur
        blurredImg = imgaussfilt(plateImg, sigma);

        % Add Gaussian noise
        degradedImg = imnoise( ...
            blurredImg, 'gaussian', 0, variance);

        %% GENERATE OUTPUT NAME

        [~, sourceStem, ~] = fileparts(originalName);

        outputName = sprintf('%s_%s.png', ...
            sourceStem, lower(levels{levelIndex}));

        outputPath = fullfile(outputFolder, outputName);

        imwrite(degradedImg, outputPath);

        %% DISPLAY DEGRADED IMAGE IN COMPARISON

        nexttile;
        imshow(degradedImg);

        title(sprintf('%s\nSigma %.1f', ...
            levels{levelIndex}, sigma));

        %% RECORD EXPERIMENT PARAMETERS

        row = row + 1;

        OriginalImage(row) = string(originalName);
        DegradedImage(row) = string(outputName);
        Level(row) = string(levels{levelIndex});

        BlurSigma(row) = sigma;
        NoiseVariance(row) = variance;

        fprintf('Generated: %s\n', outputName);

    end

    %% SAVE COMPARISON FIGURE

    comparisonName = sprintf( ...
        'plate_comparison_%02d.png', imageIndex);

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
    NoiseVariance, ...
    RandomSeed);

writetable(mapping, ...
    fullfile(experimentFolder, 'mapping.csv'));

%% COMPLETION SUMMARY

fprintf('\n========================================\n');
fprintf('PLATE-ONLY GAUSSIAN EXPERIMENT FINISHED\n');
fprintf('========================================\n');

fprintf('Available plates: %d\n', numAvailable);
fprintf('Selected plates: %d\n', numSamples);
fprintf('Degraded images generated: %d\n', row);

fprintf('\nOutput folder:\n%s\n', outputFolder);

fprintf('\nComparison folder:\n%s\n', comparisonFolder);

fprintf('\nMapping saved successfully.\n');

fprintf('========================================\n');
