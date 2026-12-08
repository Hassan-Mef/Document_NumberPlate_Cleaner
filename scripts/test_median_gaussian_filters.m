
clc;
clear;
close all;

%% Project paths
projectRoot = fileparts(fileparts(mfilename('fullpath')));

degradedDir = fullfile(projectRoot, ...
    'experiments', 'strong_degradation', ...
    'gaussian_blur_noise', 'plate_only', 'degraded');

originalDir = fullfile(projectRoot, ...
    'datasets', 'number_plates', ...
    'plate_crops', 'original');

mappingFile = fullfile(projectRoot, ...
    'experiments', 'strong_degradation', ...
    'gaussian_blur_noise', 'plate_only', 'mapping.csv');

outputDir = fullfile(projectRoot, ...
    'experiments', 'strong_degradation', ...
    'gaussian_blur_noise', 'plate_only', 'filter_tests');

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

%% Read dataset mapping
opts = detectImportOptions(mappingFile, 'Delimiter', ',');
opts.VariableNamingRule = 'preserve';

mapping = readtable(mappingFile, opts);

disp(mapping.Properties.VariableNames);

numImages = height(mapping);

fprintf('Testing filters on %d degraded images...\n', numImages);

%% Process images
for i = 1:numImages

    degradedName = char(string(mapping.DegradedImage(i)));
    originalName = char(string(mapping.OriginalImage(i)));

    degradedPath = fullfile(degradedDir, degradedName);
    originalPath = fullfile(originalDir, originalName);

    if ~isfile(degradedPath) || ~isfile(originalPath)
        fprintf('Skipping missing image: %s\n', degradedName);
        continue;
    end

    % Read images
    degraded = imread(degradedPath);
    original = imread(originalPath);

    % Convert to grayscale
    if size(degraded, 3) == 3
        degradedGray = rgb2gray(degraded);
    else
        degradedGray = degraded;
    end

    if size(original, 3) == 3
        originalGray = rgb2gray(original);
    else
        originalGray = original;
    end

    %% Method 1: Median filter
    medianResult = medfilt2(degradedGray, [3 3], 'symmetric');

    %% Method 2: Gaussian filter
    gaussianResult = imgaussfilt(degradedGray, 0.5, ...
        'FilterSize', 3);

    %% Save restored images
    [~, imageStem, ~] = fileparts(degradedName);

    imwrite(medianResult, fullfile(outputDir, ...
        [imageStem '_median.png']));

    imwrite(gaussianResult, fullfile(outputDir, ...
        [imageStem '_gaussian.png']));

    %% Save side-by-side comparison without opening GUI windows
    fig = figure('Visible', 'off');

    tiledlayout(1, 4, 'Padding', 'compact');

    nexttile;
    imshow(originalGray);
    title('Original');

    nexttile;
    imshow(degradedGray);
    title('Degraded');

    nexttile;
    imshow(medianResult);
    title('Median 3x3');

    nexttile;
    imshow(gaussianResult);
    title('Gaussian');

    comparisonPath = fullfile(outputDir, ...
        [imageStem '_comparison.png']);

    exportgraphics(fig, comparisonPath);
    close(fig);

    fprintf('Processed %d/%d: %s\n', i, numImages, degradedName);

end

fprintf('\nFilter experiments completed!\n');
fprintf('Results saved in:\n%s\n', outputDir);
