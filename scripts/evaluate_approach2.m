
clc;
clear;
close all;

%% 1. PROJECT PATHS

projectRoot = fileparts(fileparts(mfilename('fullpath')));

evaluationFolder = fullfile(projectRoot, ...
    'results', 'approach2', 'evaluation');

detailedFile = fullfile(evaluationFolder, ...
    'approach2_detailed.csv');

graphFolder = fullfile(evaluationFolder, 'graphs');

if ~isfolder(graphFolder)
    mkdir(graphFolder);
end

%% 2. LOAD APPROACH 2 RESULTS

opts = detectImportOptions(detailedFile);
opts.VariableNamingRule = 'preserve';

data = readtable(detailedFile, opts);

levels = ["Mild", "Moderate", "Severe"];

methods = ["Degraded", "FIR_A_Order10", ...
    "FIR_B_Order20", "FIR_C_Order30", ...
    "Gaussian", "Median"];

methodLabels = {'Degraded', 'FIR A', 'FIR B', ...
    'FIR C', 'Gaussian', 'Median'};

numLevels = length(levels);
numMethods = length(methods);

fprintf('Approach 2 evaluation loaded.\n');
fprintf('Measurements: %d\n', height(data));

%% 3. CALCULATE AVERAGE METRICS

meanMSE = zeros(numLevels, numMethods);
meanPSNR = zeros(numLevels, numMethods);
meanSSIM = zeros(numLevels, numMethods);

for i = 1:numLevels

    for j = 1:numMethods

        selected = string(data.Level) == levels(i) & ...
                   string(data.Method) == methods(j);

        if ~any(selected)
            error('Missing data for %s / %s.', ...
                levels(i), methods(j));
        end

        meanMSE(i,j) = mean(data.MSE(selected));
        meanPSNR(i,j) = mean(data.PSNR(selected));
        meanSSIM(i,j) = mean(data.SSIM(selected));

    end

end

%% 4. SAVE OVERALL SUMMARY

summaryLevel = strings(0,1);
summaryMethod = strings(0,1);
overallMSE = [];
overallPSNR = [];
overallSSIM = [];

for j = 1:numMethods

    selected = string(data.Method) == methods(j);

    summaryLevel(end+1,1) = "All";
    summaryMethod(end+1,1) = methods(j);

    overallMSE(end+1,1) = mean(data.MSE(selected));
    overallPSNR(end+1,1) = mean(data.PSNR(selected));
    overallSSIM(end+1,1) = mean(data.SSIM(selected));

end

overallSummary = table( ...
    summaryLevel, summaryMethod, ...
    overallMSE, overallPSNR, overallSSIM, ...
    'VariableNames', ...
    {'Level','Method','MeanMSE','MeanPSNR','MeanSSIM'});

writetable(overallSummary, ...
    fullfile(evaluationFolder, ...
    'approach2_overall_summary.csv'));

%% 5. GRAPH 1: AVERAGE MSE

fig = figure('Visible','off');

bar(meanMSE, 'grouped');

set(gca, 'XTick', 1:numLevels, ...
    'XTickLabel', cellstr(levels));

xlabel('Degradation Level');
ylabel('Mean Squared Error');
title('Average MSE Comparison - Approach 2');

legend(methodLabels, 'Location','bestoutside');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'average_mse.png'));

close(fig);

%% 6. GRAPH 2: AVERAGE PSNR

fig = figure('Visible','off');

bar(meanPSNR, 'grouped');

set(gca, 'XTick', 1:numLevels, ...
    'XTickLabel', cellstr(levels));

xlabel('Degradation Level');
ylabel('PSNR (dB)');
title('Average PSNR Comparison - Approach 2');

legend(methodLabels, 'Location','bestoutside');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'average_psnr.png'));

close(fig);

%% 7. GRAPH 3: AVERAGE SSIM

fig = figure('Visible','off');

bar(meanSSIM, 'grouped');

set(gca, 'XTick', 1:numLevels, ...
    'XTickLabel', cellstr(levels));

xlabel('Degradation Level');
ylabel('SSIM');
title('Average SSIM Comparison - Approach 2');

ylim([0 1]);

legend(methodLabels, 'Location','bestoutside');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'average_ssim.png'));

close(fig);

%% 8. PREPARE PER-IMAGE SSIM DATA

imageNames = unique(string(data.ImageName), 'stable');

numImages = length(imageNames);

ssimMatrix = zeros(numImages, numMethods);
imageLevels = strings(numImages,1);

for j = 1:numMethods

    selected = string(data.Method) == methods(j);
    methodData = data(selected,:);

    [found, locations] = ismember( ...
        imageNames, string(methodData.ImageName));

    if ~all(found)
        error('Missing per-image SSIM measurements.');
    end

    ssimMatrix(:,j) = methodData.SSIM(locations);

    if j == 1
        imageLevels = string(methodData.Level(locations));
    end

end

%% 9. SORT IMAGES BY DEGRADATION LEVEL

levelRank = zeros(numImages,1);

for i = 1:numLevels
    levelRank(imageLevels == levels(i)) = i;
end

[~, sortIndex] = sort(levelRank);

imageNames = imageNames(sortIndex);
imageLevels = imageLevels(sortIndex);
ssimMatrix = ssimMatrix(sortIndex,:);

%% 10. GRAPH 4: SSIM FOR ALL IMAGES

fig = figure('Visible','off');

plot(ssimMatrix, 'LineWidth',1);

xlabel('Image Number');
ylabel('SSIM');
title('SSIM Across All Images - Approach 2');

legend(methodLabels, 'Location','bestoutside');

ylim([0 1]);
grid on;

xline(60.5, '--k', 'Moderate starts');
xline(120.5, '--k', 'Severe starts');

exportgraphics(fig, ...
    fullfile(graphFolder,'ssim_all_images.png'));

close(fig);

%% 11. CALCULATE SSIM IMPROVEMENT

% Improvement is measured against the degraded baseline.

ssimImprovement = ...
    ssimMatrix(:,2:end) - ssimMatrix(:,1);

improvementLabels = methodLabels(2:end);

improvementTable = table( ...
    imageNames, imageLevels, ...
    ssimImprovement(:,1), ...
    ssimImprovement(:,2), ...
    ssimImprovement(:,3), ...
    ssimImprovement(:,4), ...
    ssimImprovement(:,5), ...
    'VariableNames', { ...
    'ImageName', 'Level', ...
    'FIR_A_Improvement', ...
    'FIR_B_Improvement', ...
    'FIR_C_Improvement', ...
    'Gaussian_Improvement', ...
    'Median_Improvement'});

writetable(improvementTable, ...
    fullfile(evaluationFolder, ...
    'approach2_ssim_improvement.csv'));

%% 12. GRAPH 5: SSIM IMPROVEMENT

fig = figure('Visible','off');

plot(ssimImprovement, 'LineWidth',1);

hold on;
yline(0, '--k');

xlabel('Image Number');
ylabel('SSIM Improvement');
title('SSIM Improvement Across All Images - Approach 2');

legend(improvementLabels, 'Location','bestoutside');

xline(60.5, '--k');
xline(120.5, '--k');

grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'ssim_improvement.png'));

close(fig);

%% 13. CLASSIFY SSIM IMPROVEMENT

classification = strings(numImages, numMethods-1);

for i = 1:numImages

    for j = 1:numMethods-1

        value = ssimImprovement(i,j);

        if value > 0.01
            classification(i,j) = "Improved";

        elseif value < -0.01
            classification(i,j) = "Worsened";

        else
            classification(i,j) = "Unchanged";

        end

    end

end

fprintf('\nSSIM IMPROVEMENT CLASSIFICATION\n');

for j = 1:numMethods-1

    fprintf('\n%s:\n', improvementLabels{j});

    fprintf('Improved: %d\n', ...
        sum(classification(:,j) == "Improved"));

    fprintf('Worsened: %d\n', ...
        sum(classification(:,j) == "Worsened"));

    fprintf('Unchanged: %d\n', ...
        sum(classification(:,j) == "Unchanged"));

end

%% 14. DISPLAY SUMMARY

fprintf('\n====================================\n');
fprintf('APPROACH 2 EVALUATION COMPLETED\n');
fprintf('====================================\n');

disp(overallSummary);

fprintf('\nGraphs saved in:\n%s\n', graphFolder);

fprintf('\nEvaluation files saved in:\n%s\n', ...
    evaluationFolder);
