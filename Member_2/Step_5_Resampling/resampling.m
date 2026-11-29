
%% Project paths

projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

%% Load current image data

analysisFile = fullfile(dataFolder, ...
    [sourceStem '_analysis_data.mat']);

samplingFile = fullfile(dataFolder, ...
    [sourceStem '_sampling_data.mat']);

if ~isfile(analysisFile) || ~isfile(samplingFile)
    error('Required data files not found for %s', sourceName);
end

load(analysisFile, 'grayImg', 'rows', 'cols');
load(samplingFile, 'downsampled', 'antiAliased', 'D');

fprintf('Resampling: %s\n', sourceName);

%% Upsampling

targetSize = [rows cols];

% Nearest-neighbour interpolation
nearestImg = imresize(downsampled, targetSize, 'nearest');

% Bilinear interpolation
bilinearImg = imresize(downsampled, targetSize, 'bilinear');

%% Display results

if showFigures

    figure('Name', 'Step 5 - Resampling');

    subplot(2,2,1);
    imshow(grayImg);
    title('Original Image');

    subplot(2,2,2);
    imshow(downsampled);
    title('Downsampled Image');

    subplot(2,2,3);
    imshow(nearestImg);
    title('Nearest Neighbour');

    subplot(2,2,4);
    imshow(bilinearImg);
    title('Bilinear Interpolation');

end

%% Save results

save(fullfile(dataFolder, ...
    [sourceStem '_resampling_data.mat']), ...
    'nearestImg', 'bilinearImg', ...
    'sourceName', 'sourceStem');

disp('Step 5 completed.');

%% Project paths

projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

%% Load current image data

analysisFile = fullfile(dataFolder, ...
    [sourceStem '_analysis_data.mat']);

samplingFile = fullfile(dataFolder, ...
    [sourceStem '_sampling_data.mat']);

if ~isfile(analysisFile) || ~isfile(samplingFile)
    error('Required data files not found for %s', sourceName);
end

load(analysisFile, 'grayImg', 'rows', 'cols');
load(samplingFile, 'downsampled', 'antiAliased', 'D');

fprintf('Resampling: %s\n', sourceName);

%% Upsampling

targetSize = [rows cols];

% Nearest-neighbour interpolation
nearestImg = imresize(downsampled, targetSize, 'nearest');

% Bilinear interpolation
bilinearImg = imresize(downsampled, targetSize, 'bilinear');

%% Display results

if showFigures

    figure('Name', 'Step 5 - Resampling');

    subplot(2,2,1);
    imshow(grayImg);
    title('Original Image');

    subplot(2,2,2);
    imshow(downsampled);
    title('Downsampled Image');

    subplot(2,2,3);
    imshow(nearestImg);
    title('Nearest Neighbour');

    subplot(2,2,4);
    imshow(bilinearImg);
    title('Bilinear Interpolation');

end

%% Save results

save(fullfile(dataFolder, ...
    [sourceStem '_resampling_data.mat']), ...
    'nearestImg', 'bilinearImg', ...
    'sourceName', 'sourceStem');

disp('Step 5 completed.');
