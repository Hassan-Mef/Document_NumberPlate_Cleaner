
%% Project paths

projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, 'results', 'intermediate');

%% Load previous step data

load(fullfile(dataFolder, 'analysis_data.mat'));
load(fullfile(dataFolder, 'sampling_data.mat'));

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

save(fullfile(dataFolder, 'resampling_data.mat'), ...
    'nearestImg', 'bilinearImg');

disp('Step 5 completed.');