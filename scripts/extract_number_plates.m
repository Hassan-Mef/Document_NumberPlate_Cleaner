
clc;
close all;

%% PROJECT PATHS

% Script location: scripts/extract_number_plates.m

projectRoot = fileparts(fileparts(mfilename('fullpath')));

originalFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'original');

outputFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'plate_crops', 'original');

previewFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'plate_crops', 'previews');

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

if ~isfolder(previewFolder)
    mkdir(previewFolder);
end

%% FIND ORIGINAL IMAGES

extensions = {'*.jpg', '*.jpeg', '*.png'};

imageFiles = [];

for i = 1:length(extensions)

    currentFiles = dir(fullfile(originalFolder, extensions{i}));

    imageFiles = [imageFiles; currentFiles];

end

if isempty(imageFiles)
    error('No original images found.');
end

% Sort filenames
[~, sortIndex] = sort({imageFiles.name});
imageFiles = imageFiles(sortIndex);

numImages = length(imageFiles);

fprintf('Total original images found: %d\n', numImages);

%% INITIALIZE MAPPING DATA

OriginalImage = strings(numImages, 1);
CropImage = strings(numImages, 1);

X1 = zeros(numImages, 1);
Y1 = zeros(numImages, 1);
X2 = zeros(numImages, 1);
Y2 = zeros(numImages, 1);

cropCount = 0;
failedCount = 0;

% Store crops for preview generation
cropImages = cell(numImages, 1);

%% PROCESS EACH IMAGE

for imageIndex = 1:numImages

    originalName = imageFiles(imageIndex).name;

    originalPath = fullfile(originalFolder, originalName);

    fprintf('\nProcessing %d/%d: %s\n', ...
        imageIndex, numImages, originalName);

    try

        %% READ ORIGINAL IMAGE

        img = imread(originalPath);

        [imageHeight, imageWidth, ~] = size(img);

        %% EXTRACT BOUNDING BOX FROM FILENAME

        % CCPD filename structure:
        % field1-field2-X1&Y1_X2&Y2-...

        tokens = regexp(originalName, ...
            '^[^-]+-[^-]+-(\d+)&(\d+)_(\d+)&(\d+)-', ...
            'tokens', 'once');

        if isempty(tokens)
            error('Could not extract bounding-box coordinates.');
        end

        x1 = str2double(tokens{1});
        y1 = str2double(tokens{2});
        x2 = str2double(tokens{3});
        y2 = str2double(tokens{4});

        %% VALIDATE COORDINATES

        if any(~isfinite([x1 y1 x2 y2]))
            error('Invalid bounding-box coordinates.');
        end

        % Clamp coordinates to image boundaries
        x1 = max(1, min(imageWidth, x1));
        x2 = max(1, min(imageWidth, x2));

        y1 = max(1, min(imageHeight, y1));
        y2 = max(1, min(imageHeight, y2));

        if x2 <= x1 || y2 <= y1
            error('Invalid or empty bounding box.');
        end

        %% CROP NUMBER PLATE

        plateCrop = img(y1:y2, x1:x2, :);

        %% GENERATE OUTPUT NAME

        [~, sourceStem, ~] = fileparts(originalName);

        cropName = [sourceStem '_crop.png'];

        cropPath = fullfile(outputFolder, cropName);

        %% SAVE CROPPED IMAGE

        imwrite(plateCrop, cropPath);

        %% RECORD MAPPING

        cropCount = cropCount + 1;

        OriginalImage(cropCount) = string(originalName);
        CropImage(cropCount) = string(cropName);

        X1(cropCount) = x1;
        Y1(cropCount) = y1;
        X2(cropCount) = x2;
        Y2(cropCount) = y2;

        cropImages{cropCount} = plateCrop;

        fprintf('Crop saved: %s\n', cropName);
        fprintf('Crop dimensions: %d x %d\n', ...
            size(plateCrop, 1), size(plateCrop, 2));

    catch ME

        failedCount = failedCount + 1;

        fprintf('FAILED: %s\n', ME.message);

    end

end

%% SAVE MAPPING CSV

% Remove unused rows if any images failed

OriginalImage = OriginalImage(1:cropCount);
CropImage = CropImage(1:cropCount);

X1 = X1(1:cropCount);
Y1 = Y1(1:cropCount);
X2 = X2(1:cropCount);
Y2 = Y2(1:cropCount);

mapping = table( ...
    OriginalImage, CropImage, ...
    X1, Y1, X2, Y2);

mappingPath = fullfile( ...
    projectRoot, ...
    'datasets', 'number_plates', ...
    'plate_crops', 'mapping.csv');

writetable(mapping, mappingPath);

%% GENERATE PREVIEW CONTACT SHEETS

fprintf('\nGenerating preview contact sheets...\n');

imagesPerPage = 20;

numPages = ceil(cropCount / imagesPerPage);

for pageIndex = 1:numPages

    firstIndex = (pageIndex - 1) * imagesPerPage + 1;

    lastIndex = min( ...
        pageIndex * imagesPerPage, cropCount);

    fig = figure('Visible', 'off');

    for i = firstIndex:lastIndex

        subplot(4, 5, i - firstIndex + 1);

        imshow(cropImages{i});

        title(sprintf('Plate %03d', i));

    end

    previewName = sprintf( ...
        'plate_preview_%02d.png', pageIndex);

    exportgraphics(fig, ...
        fullfile(previewFolder, previewName));

    close(fig);

end

%% FINAL SUMMARY

fprintf('\n========================================\n');
fprintf('NUMBER PLATE EXTRACTION COMPLETED\n');
fprintf('========================================\n');

fprintf('Original images: %d\n', numImages);
fprintf('Successfully cropped: %d\n', cropCount);
fprintf('Failed: %d\n', failedCount);

fprintf('\nCropped images saved in:\n%s\n', outputFolder);

fprintf('\nMapping CSV saved at:\n%s\n', mappingPath);

fprintf('\nPreview sheets saved in:\n%s\n', previewFolder);

fprintf('========================================\n');
