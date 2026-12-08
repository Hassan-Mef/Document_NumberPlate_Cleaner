
clc;
clear;
close all;

%% APPROACH 2: PLATE-ONLY EIGHT-STEP METHODOLOGY
% Original implementation is preserved.
% This script processes the separate plate-only dataset.

%% PROJECT PATHS

projectRoot = fileparts(fileparts(mfilename('fullpath')));

plateRoot = fullfile(projectRoot, ...
    'experiments', 'strong_degradation', ...
    'gaussian_blur_noise', 'plate_only');

originalFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', ...
    'plate_crops', 'original');

degradedFolder = fullfile(plateRoot, 'degraded');
mappingFile = fullfile(plateRoot, 'mapping.csv');

outputRoot = fullfile(projectRoot, 'results', 'approach2');

intermediateFolder = fullfile(outputRoot, 'intermediate');
finalFolder = fullfile(outputRoot, 'final');
figureFolder = fullfile(outputRoot, 'figures');
evaluationFolder = fullfile(outputRoot, 'evaluation');

folders = {intermediateFolder, finalFolder, ...
    figureFolder, evaluationFolder};

for k = 1:length(folders)
    if ~isfolder(folders{k})
        mkdir(folders{k});
    end
end

%% CONFIGURATION

showFigures = false;

% Same parameters as original methodology
D = 4;

% Original FIR design
order = 20;
cutoff = 0.25;

% Step 7 FIR configurations
orders = [10 20 30];
cutoffs = [0.20 0.25 0.30];

% Additional restoration methods
medianWindow = [3 3];
gaussianSigma = 0.5;
gaussianFilterSize = 3;

%% LOAD DATASET MAPPING

opts = detectImportOptions(mappingFile, 'Delimiter', ',');
opts.VariableNamingRule = 'preserve';

mapping = readtable(mappingFile, opts);

numImages = height(mapping);

fprintf('\n====================================\n');
fprintf('APPROACH 2: PLATE-ONLY METHODOLOGY\n');
fprintf('Images to process: %d\n', numImages);
fprintf('====================================\n');

%% PREPARE EVALUATION STORAGE

ImageName = strings(0,1);
Level = strings(0,1);
Method = strings(0,1);

MSE = [];
PSNR = [];
SSIM = [];

successfulImages = 0;
failedImages = 0;

%% PROCESS ALL DEGRADED PLATES

for imageIndex = 1:numImages

    degradedName = char(string(mapping.DegradedImage(imageIndex)));
    originalName = char(string(mapping.OriginalImage(imageIndex)));
    degradationLevel = string(mapping.Level(imageIndex));

    fprintf('\n------------------------------------\n');
    fprintf('IMAGE %d / %d\n', imageIndex, numImages);
    fprintf('%s\n', degradedName);
    fprintf('------------------------------------\n');

    try

        %% STEP 1: ACQUIRE AND ANALYSE

        degradedPath = fullfile(degradedFolder, degradedName);
        originalPath = fullfile(originalFolder, originalName);

        if ~isfile(degradedPath) || ~isfile(originalPath)
            error('Original or degraded image is missing.');
        end

        rgbImg = imread(degradedPath);
        referenceImg = imread(originalPath);

        if size(rgbImg, 3) == 3
            grayImg = rgb2gray(rgbImg);
        else
            grayImg = rgbImg;
        end

        if size(referenceImg, 3) == 3
            referenceGray = rgb2gray(referenceImg);
        else
            referenceGray = referenceImg;
        end

        grayImg = im2double(grayImg);
        referenceGray = im2double(referenceGray);

        if ~isequal(size(grayImg), size(referenceGray))
            error('Original and degraded dimensions do not match.');
        end

        [rows, cols] = size(grayImg);

        [~, sourceStem, ~] = fileparts(degradedName);

        fprintf('Dimensions: %d x %d\n', rows, cols);
        fprintf('Mean intensity: %.4f\n', mean(grayImg(:)));
        fprintf('Standard deviation: %.4f\n', std(grayImg(:)));

        save(fullfile(intermediateFolder, ...
            [sourceStem '_step1.mat']), ...
            'grayImg', 'referenceGray', 'rows', 'cols');

        %% STEP 2: BUILD THE LTI SYSTEM

        h = [1 2 1] / 4;

        kernel = h' * h;

        ltiImg = conv2(grayImg, kernel, 'same');

        x1 = rand(size(grayImg));
        x2 = rand(size(grayImg));

        a = 2;
        b = 3;

        yCombined = conv2(a*x1 + b*x2, kernel, 'same');

        ySeparate = a*conv2(x1, kernel, 'same') + ...
            b*conv2(x2, kernel, 'same');

        linearityError = max(abs(yCombined(:) - ySeparate(:)));

        fprintf('LTI linearity error: %.12f\n', linearityError);

        save(fullfile(intermediateFolder, ...
            [sourceStem '_step2.mat']), ...
            'h', 'kernel', 'ltiImg', 'linearityError');

        %% STEP 3: Z-TRANSFORM ANALYSIS

        bZ = h;
        aZ = 1;

        zerosH = roots(bZ);
        polesH = roots(aZ);

        [H, w] = freqz(bZ, aZ, 512);

        magnitude = abs(H);
        phase = angle(H);

        fprintf('H(z) = 0.25 + 0.5z^(-1) + 0.25z^(-2)\n');

        save(fullfile(intermediateFolder, ...
            [sourceStem '_step3.mat']), ...
            'bZ', 'aZ', 'zerosH', 'polesH', ...
            'H', 'w', 'magnitude', 'phase');

        %% STEP 4: SAMPLING AND NYQUIST

        downsampled = grayImg(1:D:end, 1:D:end);

        antiAliasKernel = h' * h;

        filteredImg = conv2(grayImg, antiAliasKernel, 'same');

        antiAliased = filteredImg(1:D:end, 1:D:end);

        save(fullfile(intermediateFolder, ...
            [sourceStem '_step4.mat']), ...
            'downsampled', 'antiAliased', 'D');

        %% STEP 5: RESAMPLING

        targetSize = [rows cols];

        nearestImg = imresize(downsampled, targetSize, 'nearest');

        bilinearImg = imresize(downsampled, targetSize, 'bilinear');

        save(fullfile(intermediateFolder, ...
            [sourceStem '_step5.mat']), ...
            'nearestImg', 'bilinearImg');

        %% STEP 6: FIR FILTER DESIGN AND ANALYSIS

        hLow = fir1(order, cutoff, ...
            'low', hamming(order+1));

        hHigh = fir1(order, cutoff, ...
            'high', hamming(order+1));

        [Hlow, wFIR] = freqz(hLow, 1, 512);
        [Hhigh, ~] = freqz(hHigh, 1, 512);

        lowpassImg = conv2(grayImg, hLow, 'same');
        lowpassImg = conv2(lowpassImg, hLow', 'same');

        lowpassImg = min(max(lowpassImg, 0), 1);

        save(fullfile(intermediateFolder, ...
            [sourceStem '_step6.mat']), ...
            'hLow', 'hHigh', 'Hlow', 'Hhigh', ...
            'wFIR', 'lowpassImg', 'order', 'cutoff');

        %% STEP 7: APPLY AND DECIDE

        % FIR A, B and C
        filteredImages = cell(1,3);

        for j = 1:3

            firKernel = fir1(orders(j), cutoffs(j), ...
                'low', hamming(orders(j)+1));

            tempImg = conv2(grayImg, firKernel, 'same');

            outputImg = conv2(tempImg, firKernel', 'same');

            filteredImages{j} = min(max(outputImg, 0), 1);

        end

        % Gaussian filtering
        gaussianImg = imgaussfilt(grayImg, gaussianSigma, ...
            'FilterSize', gaussianFilterSize);

        % Median filtering
        medianImg = medfilt2(grayImg, medianWindow, 'symmetric');

        candidateNames = {
            'Degraded'
            'FIR_A_Order10'
            'FIR_B_Order20'
            'FIR_C_Order30'
            'Gaussian'
            'Median'
            };

        candidateImages = {
            grayImg
            filteredImages{1}
            filteredImages{2}
            filteredImages{3}
            gaussianImg
            medianImg
            };

        numCandidates = length(candidateImages);

        mseValues = zeros(numCandidates,1);
        psnrValues = zeros(numCandidates,1);
        ssimValues = zeros(numCandidates,1);

        for j = 1:numCandidates

            candidate = candidateImages{j};

            difference = candidate - referenceGray;

            mseValues(j) = mean(difference(:).^2);

            if mseValues(j) == 0
                psnrValues(j) = Inf;
            else
                psnrValues(j) = 10*log10(1/mseValues(j));
            end

            ssimValues(j) = ssim(candidate, referenceGray);

            ImageName(end+1,1) = string(degradedName);
            Level(end+1,1) = degradationLevel;
            Method(end+1,1) = string(candidateNames{j});

            MSE(end+1,1) = mseValues(j);
            PSNR(end+1,1) = psnrValues(j);
            SSIM(end+1,1) = ssimValues(j);

        end

        % Select the candidate with highest SSIM
        [bestSSIM, bestIndex] = max(ssimValues);

        selectedImg = candidateImages{bestIndex};
        bestCandidate = candidateNames{bestIndex};

        fprintf('\nCandidate results:\n');

        for j = 1:numCandidates
            fprintf('%-18s MSE %.6f | PSNR %.3f | SSIM %.5f\n', ...
                candidateNames{j}, mseValues(j), ...
                psnrValues(j), ssimValues(j));
        end

        fprintf('Selected: %s (SSIM %.5f)\n', ...
            bestCandidate, bestSSIM);

        save(fullfile(intermediateFolder, ...
            [sourceStem '_step7.mat']), ...
            'candidateNames', 'candidateImages', ...
            'mseValues', 'psnrValues', 'ssimValues', ...
            'bestIndex', 'selectedImg', 'bestCandidate');

        %% STEP 8: FINAL IMAGE RESULT


        % Preserve the selected restoration
        finalImg = selectedImg;

        % Generate contrast-enhanced candidate
        minValue = min(selectedImg(:));
        maxValue = max(selectedImg(:));

        if maxValue > minValue

            enhancedImg = (selectedImg - minValue) / ...
                (maxValue - minValue);

        else

            enhancedImg = selectedImg;

        end

        % Compare before and after contrast enhancement
        ssimOriginal = ssim(selectedImg, referenceGray);
        ssimEnhanced = ssim(enhancedImg, referenceGray);

        % Select the better result
        if ssimEnhanced > ssimOriginal

            finalImg = enhancedImg;
            fprintf('Step 8: Contrast enhancement improved SSIM.\n');

        else

            fprintf('Step 8: Original restoration retained.\n');

        end

        fprintf('SSIM before enhancement: %.5f\n', ssimOriginal);
        fprintf('SSIM after enhancement:  %.5f\n', ssimEnhanced);

        % Save final selected image
        imwrite(finalImg, fullfile(finalFolder, ...
            [sourceStem '_final.png']));

        % Save individual method outputs for comparison
        methodFolders = {'FIR_A', 'FIR_B', 'FIR_C', ...
            'Gaussian', 'Median'};

        for j = 1:length(methodFolders)

            methodFolder = fullfile(finalFolder, methodFolders{j});

            if ~isfolder(methodFolder)
                mkdir(methodFolder);
            end

            imwrite(candidateImages{j+1}, ...
                fullfile(methodFolder, [sourceStem '.png']));

        end

        % Save final comparison figures only for selected samples
        if showFigures || imageIndex <= 6

            fig = figure('Visible', 'off');

            tiledlayout(2,4, 'Padding', 'compact');

            nexttile; imshow(referenceGray); title('Original');
            nexttile; imshow(grayImg); title('Degraded');
            nexttile; imshow(filteredImages{1}); title('FIR A');
            nexttile; imshow(filteredImages{2}); title('FIR B');
            nexttile; imshow(filteredImages{3}); title('FIR C');
            nexttile; imshow(gaussianImg); title('Gaussian');
            nexttile; imshow(medianImg); title('Median');
            nexttile; imshow(finalImg); title('Selected Final');

            exportgraphics(fig, fullfile(figureFolder, ...
                [sourceStem '_comparison.png']));

            close(fig);

        end


    catch ME

        failedImages = failedImages + 1;

        fprintf(2, 'ERROR: %s\n', ME.message);

    end

end

%% SAVE DETAILED EVALUATION

detailedResults = table( ...
    ImageName, Level, Method, MSE, PSNR, SSIM);

writetable(detailedResults, ...
    fullfile(evaluationFolder, 'approach2_detailed.csv'));

%% GENERATE SUMMARY

levels = ["Mild", "Moderate", "Severe"];

methods = ["Degraded", "FIR_A_Order10", ...
    "FIR_B_Order20", "FIR_C_Order30", ...
    "Gaussian", "Median"];

summaryLevel = strings(0,1);
summaryMethod = strings(0,1);
meanMSE = [];
meanPSNR = [];
meanSSIM = [];

for i = 1:length(levels)

    for j = 1:length(methods)

        selected = detailedResults.Level == levels(i) & ...
            detailedResults.Method == methods(j);

        if ~any(selected)
            continue;
        end

        summaryLevel(end+1,1) = levels(i);
        summaryMethod(end+1,1) = methods(j);

        meanMSE(end+1,1) = mean(detailedResults.MSE(selected));
        meanPSNR(end+1,1) = mean(detailedResults.PSNR(selected));
        meanSSIM(end+1,1) = mean(detailedResults.SSIM(selected));

    end

end

summaryResults = table( ...
    summaryLevel, summaryMethod, ...
    meanMSE, meanPSNR, meanSSIM);

writetable(summaryResults, ...
    fullfile(evaluationFolder, 'approach2_summary.csv'));

%% FINAL REPORT

fprintf('\n====================================\n');
fprintf('APPROACH 2 COMPLETED\n');
fprintf('====================================\n');

fprintf('Successfully processed: %d / %d\n', ...
    successfulImages, numImages);

fprintf('Failed images: %d\n', failedImages);

fprintf('\nEvaluation summary:\n');
disp(summaryResults);

fprintf('\nOutputs saved in:\n%s\n', outputRoot);
