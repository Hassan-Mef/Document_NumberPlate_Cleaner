
%% STEP 7: APPLY AND DECIDE
% Reference-based evaluation using MSE, PSNR and SSIM

%% Project paths

% Script location:
% methodology/Step_7_Apply_Decide/apply_decide.m

projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

% Updated dataset paths
originalFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'original');

mappingFile = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'mapping.csv');

%% Load current degraded image data

analysisFile = fullfile(dataFolder, ...
    [sourceStem '_analysis_data.mat']);

if ~isfile(analysisFile)
    error('Analysis data not found for %s', sourceName);
end

load(analysisFile, 'grayImg', 'sourceName', 'sourceStem');

fprintf('\nReference-based evaluation: %s\n', sourceName);

%% Read CSV mapping

if ~isfile(mappingFile)
    error('Image mapping CSV not found: %s', mappingFile);
end

mapping = readtable(mappingFile, ...
    'Delimiter', ',', ...
    'ReadVariableNames', true, ...
    'VariableNamingRule', 'preserve');

% Verify CSV column names

requiredColumns = {'DegradedImage', 'OriginalImage'};

if ~all(ismember(requiredColumns, mapping.Properties.VariableNames))
    error('CSV must contain DegradedImage and OriginalImage columns.');
end

%% Find corresponding original image

mappingIndex = find(strcmp( ...
    string(mapping.DegradedImage), string(sourceName)));

if isempty(mappingIndex)
    error('No original reference found for %s', sourceName);
end

if numel(mappingIndex) > 1
    error('Multiple reference mappings found for %s', sourceName);
end

originalName = char(string(mapping.OriginalImage(mappingIndex)));

originalPath = fullfile(originalFolder, originalName);

if ~isfile(originalPath)
    error('Original reference image not found: %s', originalPath);
end

fprintf('Matched original reference: %s\n', originalName);

%% Load clean reference image

referenceImg = imread(originalPath);

if size(referenceImg, 3) == 3
    referenceGray = rgb2gray(referenceImg);
else
    referenceGray = referenceImg;
end

referenceGray = im2double(referenceGray);

%% Verify image dimensions

if ~isequal(size(grayImg), size(referenceGray))
    error(['Image dimensions do not match for %s. ' ...
           'Input: %s, Reference: %s'], ...
           sourceName, mat2str(size(grayImg)), ...
           mat2str(size(referenceGray)));
end

%% Define FIR filter configurations

orders = [10 20 30];
cutoffs = [0.20 0.25 0.30];

filteredImages = cell(1, 3);

%% Apply FIR filters

for i = 1:3

    h = fir1(orders(i), cutoffs(i), ...
        'low', hamming(orders(i) + 1));

    % Horizontal filtering
    tempImg = conv2(grayImg, h, 'same');

    % Vertical filtering
    outputImg = conv2(tempImg, h', 'same');

    % Clip intensity values
    outputImg = min(max(outputImg, 0), 1);

    filteredImages{i} = outputImg;

end

%% Define candidates for evaluation

candidateNames = {
    'Degraded Input'
    'FIR Filter A - Order 10'
    'FIR Filter B - Order 20'
    'FIR Filter C - Order 30'
};

candidateImages = {
    grayImg
    filteredImages{1}
    filteredImages{2}
    filteredImages{3}
};

%% Calculate MSE, PSNR and SSIM

numCandidates = length(candidateImages);

mseValues = zeros(numCandidates, 1);
psnrValues = zeros(numCandidates, 1);
ssimValues = zeros(numCandidates, 1);

fprintf('\n========================================\n');
fprintf('REFERENCE-BASED QUALITY EVALUATION\n');
fprintf('========================================\n');

for i = 1:numCandidates

    candidate = candidateImages{i};

    % Mean Squared Error
    difference = candidate - referenceGray;
    mseValues(i) = mean(difference(:).^2);

    % Peak Signal-to-Noise Ratio
    if mseValues(i) == 0
        psnrValues(i) = Inf;
    else
        psnrValues(i) = 10 * log10(1 / mseValues(i));
    end

    % Structural Similarity Index
    ssimValues(i) = ssim(candidate, referenceGray);

    fprintf('\n%s\n', candidateNames{i});
    fprintf('MSE:  %.6f\n', mseValues(i));
    fprintf('PSNR: %.4f dB\n', psnrValues(i));
    fprintf('SSIM: %.6f\n', ssimValues(i));

end

%% Select candidate with highest SSIM

[bestSSIM, bestIndex] = max(ssimValues);

selectedImg = candidateImages{bestIndex};
bestCandidate = candidateNames{bestIndex};

fprintf('\n========================================\n');
fprintf('SELECTED RESULT\n');
fprintf('========================================\n');

fprintf('Selected candidate: %s\n', bestCandidate);
fprintf('Best SSIM: %.6f\n', bestSSIM);

%% Compare against degraded input

inputSSIM = ssimValues(1);
inputPSNR = psnrValues(1);

ssimImprovement = bestSSIM - inputSSIM;
psnrImprovement = psnrValues(bestIndex) - inputPSNR;

if bestIndex == 1
    fprintf('\nFiltering did not improve SSIM.\n');
    fprintf('Preserving the degraded input image.\n');
else
    fprintf('\nFiltering improved SSIM.\n');
    fprintf('Selected enhanced image.\n');
end

fprintf('SSIM improvement: %.6f\n', ssimImprovement);
fprintf('PSNR improvement: %.4f dB\n', psnrImprovement);

%% Display comparison

if showFigures

    figure('Name', 'Step 7 - Reference-based Comparison');

    subplot(2, 3, 1);
    imshow(referenceGray);
    title('Clean Reference');

    subplot(2, 3, 2);
    imshow(grayImg);
    title('Degraded Input');

    subplot(2, 3, 3);
    imshow(filteredImages{1});
    title('FIR A - Order 10');

    subplot(2, 3, 4);
    imshow(filteredImages{2});
    title('FIR B - Order 20');

    subplot(2, 3, 5);
    imshow(filteredImages{3});
    title('FIR C - Order 30');

    subplot(2, 3, 6);
    imshow(selectedImg);
    title('Selected Output');

end

%% Save evaluation results

comparisonFile = fullfile(dataFolder, ...
    [sourceStem '_comparison_data.mat']);

save(comparisonFile, ...
    'filteredImages', 'selectedImg', ...
    'orders', 'cutoffs', ...
    'referenceImg', 'referenceGray', ...
    'originalName', 'candidateNames', ...
    'mseValues', 'psnrValues', 'ssimValues', ...
    'bestIndex', 'bestCandidate', ...
    'ssimImprovement', 'psnrImprovement', ...
    'sourceName', 'sourceStem');

fprintf('\nComparison data saved: %s\n', comparisonFile);

disp('Step 7 completed.');
