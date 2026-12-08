
clc;
clear;
close all;

%% 1. PROJECT PATHS

projectRoot = fileparts(fileparts(mfilename('fullpath')));

approach1File = fullfile(projectRoot, ...
    'results', 'evaluation', 'dataset_evaluation.csv');

approach2File = fullfile(projectRoot, ...
    'results', 'approach2', 'evaluation', ...
    'approach2_detailed.csv');

outputFolder = fullfile(projectRoot, ...
    'results', 'evaluation', 'comparison');

graphFolder = fullfile(outputFolder, 'graphs');

if ~isfolder(graphFolder)
    mkdir(graphFolder);
end

%% 2. LOAD BOTH EVALUATIONS

opts1 = detectImportOptions(approach1File);
opts1.VariableNamingRule = 'preserve';
A1 = readtable(approach1File, opts1);

opts2 = detectImportOptions(approach2File);
opts2.VariableNamingRule = 'preserve';
A2 = readtable(approach2File, opts2);

fprintf('Approach 1 images: %d\n', height(A1));
fprintf('Approach 2 images: %d\n', ...
    numel(unique(string(A2.ImageName))));

%% 3. CALCULATE APPROACH 1 AVERAGES

% Common methods:
% Degraded, FIR A, FIR B, FIR C

a1MSE = [ ...
    mean(A1.Input_MSE), ...
    mean(A1.FIR_A_MSE), ...
    mean(A1.FIR_B_MSE), ...
    mean(A1.FIR_C_MSE)];

a1PSNR = [ ...
    mean(A1.Input_PSNR), ...
    mean(A1.FIR_A_PSNR), ...
    mean(A1.FIR_B_PSNR), ...
    mean(A1.FIR_C_PSNR)];

a1SSIM = [ ...
    mean(A1.Input_SSIM), ...
    mean(A1.FIR_A_SSIM), ...
    mean(A1.FIR_B_SSIM), ...
    mean(A1.FIR_C_SSIM)];

%% 4. CALCULATE APPROACH 2 OVERALL AVERAGES

methods = ["Degraded", "FIR_A_Order10", ...
    "FIR_B_Order20", "FIR_C_Order30", ...
    "Gaussian", "Median"];

methodLabels = {'Degraded', 'FIR A', 'FIR B', ...
    'FIR C', 'Gaussian', 'Median'};

a2MSE = zeros(1,6);
a2PSNR = zeros(1,6);
a2SSIM = zeros(1,6);

for j = 1:6

    selected = string(A2.Method) == methods(j);

    a2MSE(j) = mean(A2.MSE(selected));
    a2PSNR(j) = mean(A2.PSNR(selected));
    a2SSIM(j) = mean(A2.SSIM(selected));

end

%% 5. CREATE COMPARISON SUMMARY

comparisonApproach = strings(0,1);
comparisonMethod = strings(0,1);
comparisonMSE = [];
comparisonPSNR = [];
comparisonSSIM = [];

commonLabels = {'Degraded', 'FIR A', 'FIR B', 'FIR C'};

for j = 1:4

    comparisonApproach(end+1,1) = "Approach 1";
    comparisonMethod(end+1,1) = commonLabels{j};

    comparisonMSE(end+1,1) = a1MSE(j);
    comparisonPSNR(end+1,1) = a1PSNR(j);
    comparisonSSIM(end+1,1) = a1SSIM(j);

    comparisonApproach(end+1,1) = "Approach 2";
    comparisonMethod(end+1,1) = commonLabels{j};

    comparisonMSE(end+1,1) = a2MSE(j);
    comparisonPSNR(end+1,1) = a2PSNR(j);
    comparisonSSIM(end+1,1) = a2SSIM(j);

end

comparisonTable = table( ...
    comparisonApproach, comparisonMethod, ...
    comparisonMSE, comparisonPSNR, comparisonSSIM, ...
    'VariableNames', ...
    {'Approach','Method','MeanMSE','MeanPSNR','MeanSSIM'});

writetable(comparisonTable, ...
    fullfile(outputFolder, 'comparison_summary.csv'));

%% 6. GRAPH 1: APPROACH 1 VS APPROACH 2 MSE

fig = figure('Visible','off');

bar([a1MSE(:), a2MSE(1:4)']);

set(gca, 'XTick',1:4, 'XTickLabel',commonLabels);

xlabel('Method');
ylabel('Mean MSE');
title('Approach 1 vs Approach 2 - MSE');

legend('Approach 1','Approach 2','Location','best');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'approach1_vs_approach2_mse.png'));

close(fig);

%% 7. GRAPH 2: APPROACH 1 VS APPROACH 2 PSNR

fig = figure('Visible','off');

bar([a1PSNR(:), a2PSNR(1:4)']);

set(gca, 'XTick',1:4, 'XTickLabel',commonLabels);

xlabel('Method');
ylabel('Mean PSNR (dB)');
title('Approach 1 vs Approach 2 - PSNR');

legend('Approach 1','Approach 2','Location','best');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'approach1_vs_approach2_psnr.png'));

close(fig);

%% 8. GRAPH 3: APPROACH 1 VS APPROACH 2 SSIM

fig = figure('Visible','off');

bar([a1SSIM(:), a2SSIM(1:4)']);

set(gca, 'XTick',1:4, 'XTickLabel',commonLabels);

xlabel('Method');
ylabel('Mean SSIM');
title('Approach 1 vs Approach 2 - SSIM');

legend('Approach 1','Approach 2','Location','best');
ylim([0 1]);
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'approach1_vs_approach2_ssim.png'));

close(fig);

%% 9. GRAPH 4: ADDITIONAL APPROACH 2 METHODS

levels = ["Mild","Moderate","Severe"];

additionalSSIM = zeros(3,2);

for i = 1:3

    for j = 1:2

        methodIndex = j + 4;

        selected = string(A2.Level) == levels(i) & ...
                   string(A2.Method) == methods(methodIndex);

        additionalSSIM(i,j) = mean(A2.SSIM(selected));

    end

end

fig = figure('Visible','off');

bar(additionalSSIM);

set(gca, 'XTick',1:3, 'XTickLabel',cellstr(levels));

xlabel('Degradation Level');
ylabel('Mean SSIM');
title('Additional Restoration Methods - Approach 2');

legend('Gaussian','Median','Location','best');
ylim([0 1]);
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder,'approach2_additional_methods.png'));

close(fig);

%% 10. GRAPH 5: SSIM IMPROVEMENT COMPARISON

% Approach 1: improvement of each FIR method over input.
a1Improvement = [ ...
    mean(A1.FIR_A_SSIM - A1.Input_SSIM), ...
    mean(A1.FIR_B_SSIM - A1.Input_SSIM), ...
    mean(A1.FIR_C_SSIM - A1.Input_SSIM)];

% Approach 2: average per-image improvement over degraded input.
a2Improvement = zeros(1,5);

for j = 2:6

    selected = string(A2.Method) == methods(j);
    methodData = A2(selected,:);

    % Match each restored measurement to its degraded baseline.
    baseData = A2(string(A2.Method) == "Degraded",:);

    [found, locations] = ismember( ...
        string(methodData.ImageName), ...
        string(baseData.ImageName));

    if ~all(found)
        error('Unable to match all Approach 2 images.');
    end

    a2Improvement(j-1) = mean( ...
        methodData.SSIM - baseData.SSIM(locations));

end

fig = figure('Visible','off');

bar([a1Improvement(:), a2Improvement(1:3)']);

set(gca, 'XTick',1:3, ...
    'XTickLabel',{'FIR A','FIR B','FIR C'});

xlabel('Restoration Method');
ylabel('Mean SSIM Improvement');
title('SSIM Improvement: Approach 1 vs Approach 2');

legend('Approach 1','Approach 2','Location','best');
yline(0,'--k');
grid on;

exportgraphics(fig, ...
    fullfile(graphFolder, ...
    'approach_comparison_ssim_improvement.png'));

close(fig);

%% 11. SAVE APPROACH 2 ADDITIONAL METHOD SUMMARY

additionalTable = table( ...
    levels', ...
    additionalSSIM(:,1), ...
    additionalSSIM(:,2), ...
    'VariableNames', ...
    {'DegradationLevel','GaussianMeanSSIM','MedianMeanSSIM'});

writetable(additionalTable, ...
    fullfile(outputFolder, ...
    'comparison_approach2_methods.csv'));

%% 12. DISPLAY FINAL RESULTS

fprintf('\n========================================\n');
fprintf('FINAL APPROACH COMPARISON COMPLETED\n');
fprintf('========================================\n');

disp(comparisonTable);
disp(additionalTable);

fprintf('\nComparison graphs saved in:\n%s\n', graphFolder);
fprintf('\nComparison CSV files saved in:\n%s\n', outputFolder);
