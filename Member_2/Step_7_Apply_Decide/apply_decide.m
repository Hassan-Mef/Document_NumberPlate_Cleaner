
%% Project paths

projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

%% Load current image data

analysisFile = fullfile(dataFolder, ...
    [sourceStem '_analysis_data.mat']);

if ~isfile(analysisFile)
    error('Analysis data not found for %s', sourceName);
end

load(analysisFile, 'grayImg');

fprintf('Filter comparison: %s\n', sourceName);

%% Define filter configurations

orders = [10 20 30];
cutoffs = [0.20 0.25 0.30];

filteredImages = cell(1,3);

%% Apply filters

for i = 1:3

    % Design FIR low-pass filter
    h = fir1(orders(i), cutoffs(i), ...
             'low', hamming(orders(i)+1));

    % Apply horizontal filtering
    tempImg = conv2(grayImg, h, 'same');

    % Apply vertical filtering
    outputImg = conv2(tempImg, h', 'same');

    % Clip values
    outputImg = min(max(outputImg, 0), 1);

    filteredImages{i} = outputImg;

end

%% Display comparison

if showFigures

    figure('Name', 'Step 7 - Filter Comparison');

    subplot(2,2,1);
    imshow(grayImg);
    title('Degraded Input');

    subplot(2,2,2);
    imshow(filteredImages{1});
    title('Filter A: Order 10');

    subplot(2,2,3);
    imshow(filteredImages{2});
    title('Filter B: Order 20');

    subplot(2,2,4);
    imshow(filteredImages{3});
    title('Filter C: Order 30');

end

%% Calculate basic comparison measurements

fprintf('\nFilter Comparison for %s\n', sourceName);

imageVariances = zeros(1,3);
edgeMeasures = zeros(1,3);

for i = 1:3

    % Intensity variance
    imageVariance = var(filteredImages{i}(:));

    % Mean horizontal and vertical intensity differences
    horizontalGradient = mean( ...
        abs(diff(filteredImages{i},1,2)), 'all');

    verticalGradient = mean( ...
        abs(diff(filteredImages{i},1,1)), 'all');

    edgeMeasure = horizontalGradient + verticalGradient;

    imageVariances(i) = imageVariance;
    edgeMeasures(i) = edgeMeasure;

    fprintf('\nFilter %c:\n', char('A'+i-1));
    fprintf('Variance: %.6f\n', imageVariance);
    fprintf('Edge measure: %.6f\n', edgeMeasure);

end

%% Select initial configuration for final processing

selectedImg = filteredImages{2};

%% Save results

save(fullfile(dataFolder, ...
    [sourceStem '_comparison_data.mat']), ...
    'filteredImages', 'selectedImg', ...
    'orders', 'cutoffs', ...
    'imageVariances', 'edgeMeasures', ...
    'sourceName', 'sourceStem');

disp('Step 7 completed.');
