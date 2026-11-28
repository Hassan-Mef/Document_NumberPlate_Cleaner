
clc;
clear;
close all;

% Get the directory where this script is saved
scriptFolder = fileparts(mfilename('fullpath'));

% Define folders
inputFolder = fullfile(scriptFolder, 'original');
outputFolder = fullfile(scriptFolder, 'degraded_images');

% Display paths for debugging
fprintf('Input folder: %s\n', inputFolder);

% Check if input folder exists
if ~isfolder(inputFolder)
    error('Original folder not found. Check folder location.');
end

% Create output folder
if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

% Read all files from original folder
allFiles = dir(inputFolder);

% Supported image extensions
validExtensions = {'.jpg', '.jpeg', '.png', '.bmp'};

% Keep only supported image files
files = [];

for i = 1:length(allFiles)

    [~, ~, ext] = fileparts(allFiles(i).name);

    if ~allFiles(i).isdir && ...
            any(strcmpi(ext, validExtensions))

        files = [files; allFiles(i)];

    end
end

% Check number of images
numImages = min(30, length(files));

fprintf('Found %d images.\n', length(files));

if numImages == 0
    error('No supported image files found in original folder.');
end

% Process images
for i = 1:numImages

    % Read image
    img = imread(fullfile(inputFolder, files(i).name));

    % Convert to double
    img = im2double(img);


    % 1. Apply stronger Gaussian blur
    img = imgaussfilt(img, 1.8);

    % 2. Add stronger Gaussian noise
    img = imnoise(img, 'gaussian', 0, 0.008);

    % 3. Reduce contrast
    img = 0.60 * (img - 0.5) + 0.5;


    % Convert to uint8
    img = im2uint8(img);

    % Save image
    outputName = sprintf('plate_%03d_degraded.png', i);

    imwrite(img, fullfile(outputFolder, outputName));

    fprintf('Processed %d/%d: %s\n', ...
        i, numImages, files(i).name);

end

disp('All images processed successfully!');
