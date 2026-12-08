
clc;
clear;
close all;

%% 1. Project paths

projectRoot = fileparts(fileparts(mfilename('fullpath')));

plateDir = fullfile(projectRoot, ...
    'experiments', 'strong_degradation', ...
    'gaussian_blur_noise', 'plate_only');

degradedDir = fullfile(plateDir, 'degraded');
filterDir = fullfile(plateDir, 'filter_tests');

originalDir = fullfile(projectRoot, ...
    'datasets', 'number_plates', ...
    'plate_crops', 'original');

mappingFile = fullfile(plateDir, 'mapping.csv');

outputDir = fullfile(projectRoot, ...
    'results', 'evaluation');

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

%% 2. Read mapping CSV

opts = detectImportOptions(mappingFile, 'Delimiter', ',');
opts.VariableNamingRule = 'preserve';
mapping = readtable(mappingFile, opts);

numImages = height(mapping);

fprintf('Evaluating %d degraded images...\n', numImages);

%% 3. Prepare result storage

totalRows = numImages * 3;

ImageName = strings(totalRows, 1);
Level = strings(totalRows, 1);
Method = strings(totalRows, 1);

MSE = zeros(totalRows, 1);
PSNR = zeros(totalRows, 1);
SSIM = zeros(totalRows, 1);

row = 0;

%% 4. Evaluate every image

for i = 1:numImages

    originalName = string(mapping.OriginalImage(i));
    degradedName = string(mapping.DegradedImage(i));
    degradationLevel = string(mapping.Level(i));

    % Locate original and degraded images
    originalPath = fullfile(originalDir, originalName);
    degradedPath = fullfile(degradedDir, degradedName);

    % Get filename without extension
    [~, imageStem, ~] = fileparts(char(degradedName));

    % Locate filtered images
    medianPath = fullfile(filterDir, ...
        [imageStem '_median.png']);

    gaussianPath = fullfile(filterDir, ...
        [imageStem '_gaussian.png']);

    % Check that all required files exist
    if ~isfile(originalPath) || ...
       ~isfile(degradedPath) || ...
       ~isfile(medianPath) || ...
       ~isfile(gaussianPath)

        fprintf('Skipping missing files: %s\n', degradedName);
        continue;
    end

    %% Read images

    original = imread(originalPath);
    degraded = imread(degradedPath);
    medianImg = imread(medianPath);
    gaussianImg = imread(gaussianPath);

    %% Convert to grayscale if necessary

    if size(original, 3) == 3
        original = rgb2gray(original);
    end

    if size(degraded, 3) == 3
        degraded = rgb2gray(degraded);
    end

    if size(medianImg, 3) == 3
        medianImg = rgb2gray(medianImg);
    end

    if size(gaussianImg, 3) == 3
        gaussianImg = rgb2gray(gaussianImg);
    end

    %% Convert to double in range [0, 1]

    reference = im2double(original);

    testImages = { ...
        im2double(degraded), ...
        im2double(medianImg), ...
        im2double(gaussianImg)};

    methodNames = ["Degraded", "Median", "Gaussian"];

    %% Calculate metrics

    for j = 1:3

        testImage = testImages{j};

        if ~isequal(size(reference), size(testImage))
            fprintf('Dimension mismatch: %s\n', degradedName);
            continue;
        end

        % Mean Squared Error
        mseValue = mean((reference(:) - testImage(:)).^2);

        % Peak Signal-to-Noise Ratio
        if mseValue == 0
            psnrValue = Inf;
        else
            psnrValue = 10 * log10(1 / mseValue);
        end

        % Structural Similarity Index
        ssimValue = ssim(testImage, reference);

        % Store results
        row = row + 1;

        ImageName(row) = degradedName;
        Level(row) = degradationLevel;
        Method(row) = methodNames(j);

        MSE(row) = mseValue;
        PSNR(row) = psnrValue;
        SSIM(row) = ssimValue;

    end

    fprintf('Evaluated %d/%d: %s\n', i, numImages, degradedName);

end

%% 5. Create detailed results table

results = table( ...
    ImageName(1:row), ...
    Level(1:row), ...
    Method(1:row), ...
    MSE(1:row), ...
    PSNR(1:row), ...
    SSIM(1:row), ...
    'VariableNames', ...
    {'ImageName', 'Level', 'Method', 'MSE', 'PSNR', 'SSIM'});

%% 6. Save detailed results

writetable(results, fullfile(outputDir, ...
    'filter_metrics_detailed.csv'));

%% 7. Calculate averages for each level and method

levels = ["Mild", "Moderate", "Severe"];
methods = ["Degraded", "Median", "Gaussian"];

summaryLevel = strings(0, 1);
summaryMethod = strings(0, 1);
meanMSE = [];
meanPSNR = [];
meanSSIM = [];

for i = 1:length(levels)

    for j = 1:length(methods)

        selected = results.Level == levels(i) & ...
                   results.Method == methods(j);

        summaryLevel(end+1, 1) = levels(i);
        summaryMethod(end+1, 1) = methods(j);

        meanMSE(end+1, 1) = mean(results.MSE(selected));
        meanPSNR(end+1, 1) = mean(results.PSNR(selected));
        meanSSIM(end+1, 1) = mean(results.SSIM(selected));

    end

end

summaryTable = table( ...
    summaryLevel, summaryMethod, ...
    meanMSE, meanPSNR, meanSSIM, ...
    'VariableNames', ...
    {'Level', 'Method', 'MeanMSE', 'MeanPSNR', 'MeanSSIM'});

%% 8. Save summary

writetable(summaryTable, fullfile(outputDir, ...
    'filter_metrics_summary.csv'));

%% 9. Display summary

fprintf('\n========================================\n');
fprintf('       FILTER EVALUATION SUMMARY\n');
fprintf('========================================\n\n');

disp(summaryTable);

fprintf('\nDetailed results saved in:\n%s\n', outputDir);
fprintf('\nEvaluation completed: %d measurements.\n', row);
