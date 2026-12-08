
clc;
close all;

%% PROJECT PATHS

% Script location: scripts/evaluate_dataset.m
% Go one level up to reach the project root.

projectRoot = fileparts(fileparts(mfilename('fullpath')));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

outputFolder = fullfile(projectRoot, ...
    'results', 'evaluation');

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

%% FIND COMPARISON FILES

comparisonFiles = dir(fullfile(dataFolder, ...
    '*_comparison_data.mat'));

numImages = length(comparisonFiles);

if numImages == 0
    error('No comparison data files found.');
end

fprintf('Found %d comparison files.\n', numImages);

%% INITIALIZE ARRAYS

imageNames = strings(numImages, 1);

MSE = zeros(numImages, 4);
PSNR = zeros(numImages, 4);
SSIM = zeros(numImages, 4);

selectedFilter = strings(numImages, 1);
SSIMImprovement = zeros(numImages, 1);
PSNRImprovement = zeros(numImages, 1);

%% LOAD EACH IMAGE'S RESULTS

for i = 1:numImages

    filePath = fullfile(dataFolder, ...
        comparisonFiles(i).name);

    data = load(filePath);

    imageNames(i) = string(data.sourceName);

    % Columns: Input, FIR A, FIR B, FIR C
    MSE(i, :) = data.mseValues(:)';
    PSNR(i, :) = data.psnrValues(:)';
    SSIM(i, :) = data.ssimValues(:)';

    selectedFilter(i) = string(data.bestCandidate);

    SSIMImprovement(i) = data.ssimImprovement;
    PSNRImprovement(i) = data.psnrImprovement;

    fprintf('Loaded %d/%d: %s\n', ...
        i, numImages, imageNames(i));

end

%% CLASSIFY RESULTS USING SSIM

% Practical thresholds, not universal standards

classification = strings(numImages, 1);

for i = 1:numImages

    if SSIMImprovement(i) > 0.01
        classification(i) = "Improved";

    elseif SSIMImprovement(i) < -0.01
        classification(i) = "Worsened";

    else
        classification(i) = "Unchanged";

    end

end

%% CREATE DATASET TABLE

resultsTable = table( ...
    imageNames, ...
    MSE(:,1), MSE(:,2), MSE(:,3), MSE(:,4), ...
    PSNR(:,1), PSNR(:,2), PSNR(:,3), PSNR(:,4), ...
    SSIM(:,1), SSIM(:,2), SSIM(:,3), SSIM(:,4), ...
    selectedFilter, ...
    SSIMImprovement, ...
    PSNRImprovement, ...
    classification, ...
    'VariableNames', { ...
    'Image', ...
    'Input_MSE', 'FIR_A_MSE', 'FIR_B_MSE', 'FIR_C_MSE', ...
    'Input_PSNR', 'FIR_A_PSNR', 'FIR_B_PSNR', 'FIR_C_PSNR', ...
    'Input_SSIM', 'FIR_A_SSIM', 'FIR_B_SSIM', 'FIR_C_SSIM', ...
    'SelectedFilter', ...
    'SSIM_Improvement', ...
    'PSNR_Improvement', ...
    'Classification'});

%% SAVE CSV

csvPath = fullfile(outputFolder, ...
    'dataset_evaluation.csv');

writetable(resultsTable, csvPath);

%% CALCULATE AVERAGE METRICS

fprintf('\n========================================\n');
fprintf('DATASET-WIDE EVALUATION\n');
fprintf('========================================\n');

fprintf('\nAverage MSE:\n');
disp(mean(MSE, 1));

fprintf('Average PSNR:\n');
disp(mean(PSNR, 1));

fprintf('Average SSIM:\n');
disp(mean(SSIM, 1));

%% COUNT CLASSIFICATIONS

numImproved = sum(classification == "Improved");
numWorsened = sum(classification == "Worsened");
numUnchanged = sum(classification == "Unchanged");

fprintf('\nClassification:\n');
fprintf('Improved:   %d\n', numImproved);
fprintf('Worsened:   %d\n', numWorsened);
fprintf('Unchanged:  %d\n', numUnchanged);

%% COUNT FILTER SELECTIONS

fprintf('\nSelected filter frequency:\n');

[filterNames, ~, filterIndices] = unique(selectedFilter);

filterCounts = accumarray(filterIndices, 1);

filterSummary = table(filterNames, filterCounts, ...
    'VariableNames', {'SelectedFilter', 'Count'});

disp(filterSummary);

%% SAVE SUMMARY

save(fullfile(outputFolder, 'dataset_evaluation.mat'), ...
    'resultsTable', 'MSE', 'PSNR', 'SSIM', ...
    'classification', 'selectedFilter');

fprintf('\nEvaluation completed.\n');
fprintf('CSV saved at: %s\n', csvPath);

%% GENERATE DATASET GRAPHS

fprintf('\nGenerating evaluation graphs...\n');

set(0, 'DefaultFigureVisible', 'off');

filterLabels = {'Degraded', 'FIR A', 'FIR B', 'FIR C'};

graphFolder = fullfile(outputFolder, 'graphs');

if ~isfolder(graphFolder)
    mkdir(graphFolder);
end

%% GRAPH 1: AVERAGE MSE

fig = figure('Visible', 'off');

bar(mean(MSE, 1));

set(gca, 'XTick', 1:4, ...
    'XTickLabel', filterLabels);

ylabel('Mean Squared Error');
title('Average MSE Comparison');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder, 'average_mse.png'));

close(fig);

%% GRAPH 2: AVERAGE PSNR

fig = figure('Visible', 'off');

bar(mean(PSNR, 1));

set(gca, 'XTick', 1:4, ...
    'XTickLabel', filterLabels);

ylabel('PSNR (dB)');
title('Average PSNR Comparison');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder, 'average_psnr.png'));

close(fig);

%% GRAPH 3: AVERAGE SSIM

fig = figure('Visible', 'off');

bar(mean(SSIM, 1));

set(gca, 'XTick', 1:4, ...
    'XTickLabel', filterLabels);

ylabel('SSIM');
title('Average SSIM Comparison');
ylim([0 1]);
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder, 'average_ssim.png'));

close(fig);

%% GRAPH 4: SSIM IMPROVEMENT PER IMAGE

fig = figure('Visible', 'off');

bar(SSIMImprovement);

xlabel('Image Number');
ylabel('SSIM Improvement');
title('SSIM Improvement Across Images');

yline(0, '--r');

grid on;

exportgraphics(fig, ...
    fullfile(graphFolder, 'ssim_improvement.png'));

close(fig);

%% GRAPH 5: SSIM FOR ALL FILTERS ACROSS IMAGES

fig = figure('Visible', 'off');

plot(1:numImages, SSIM(:,1), '-o', ...
    'DisplayName', 'Degraded Input');

hold on;

plot(1:numImages, SSIM(:,2), '-o', ...
    'DisplayName', 'FIR A');

plot(1:numImages, SSIM(:,3), '-o', ...
    'DisplayName', 'FIR B');

plot(1:numImages, SSIM(:,4), '-o', ...
    'DisplayName', 'FIR C');

xlabel('Image Number');
ylabel('SSIM');

title('SSIM Comparison Across All Images');

legend('Location', 'best');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder, 'ssim_all_images.png'));

close(fig);

%% FINISHED

set(0, 'DefaultFigureVisible', 'on');

fprintf('\nAll graphs saved in:\n%s\n', graphFolder);
