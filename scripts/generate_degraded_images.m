
clc;
clear;
close all;

%% Get script directory

scriptFolder = fileparts(mfilename('fullpath'));

%% Define folders

inputFolder = fullfile(scriptFolder, 'original');
outputFolder = fullfile(scriptFolder, 'degraded_images');

if ~isfolder(inputFolder)
    error('Original folder not found.');
end

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

%% Read supported image files

allFiles = dir(inputFolder);

validExtensions = {'.jpg', '.jpeg', '.png', '.bmp'};

files = [];

for i = 1:length(allFiles)

    [~, ~, ext] = fileparts(allFiles(i).name);

    if ~allFiles(i).isdir && ...
            any(strcmpi(ext, validExtensions))

        files = [files; allFiles(i)];

    end
end

numImages = min(30, length(files));

if numImages == 0
    error('No supported images found.');
end

fprintf('Found %d original images.\n', length(files));
fprintf('Processing %d images.\n', numImages);

%% Create mapping table

mapping = cell(numImages, 2);

%% Process images

for i = 1:numImages

    %% Read original image

    originalName = files(i).name;

    img = imread(fullfile(inputFolder, originalName));

    img = im2double(img);

    %% Apply degradation

    img = imgaussfilt(img, 1.8);

    img = imnoise(img, 'gaussian', 0, 0.008);

    img = 0.60 * (img - 0.5) + 0.5;

    %% Convert to uint8

    img = im2uint8(img);

    %% Save degraded image

    outputName = sprintf('plate_%03d_degraded.png', i);

    imwrite(img, fullfile(outputFolder, outputName));

    %% Store original-to-degraded mapping

    mapping{i, 1} = outputName;
    mapping{i, 2} = originalName;

    fprintf('Processed %d/%d: %s\n', ...
        i, numImages, originalName);

end

%% Save mapping CSV

mappingTable = cell2table(mapping, ...
    'VariableNames', {'DegradedImage', 'OriginalImage'});

mappingFile = fullfile(scriptFolder, 'image_mapping.csv');

writetable(mappingTable, mappingFile);

fprintf('\nMapping saved: %s\n', mappingFile);

disp('All images processed successfully!');
