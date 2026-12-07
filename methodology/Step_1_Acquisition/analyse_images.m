
%% Project paths

% Script location:
% methodology/Step_1_Acquisition/analyse_images.m
%
% Go up 3 levels to reach the project root.

projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));

inputFolder = fullfile(projectRoot, ...
    'datasets', 'number_plates', 'degraded');

outputFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

%% Load current degraded image

files = dir(fullfile(inputFolder, '*.png'));

if isempty(files)
    error('No degraded PNG images found!');
end

rgbImg = imread(fullfile(inputFolder, files(imageIndex).name));

%% Convert to grayscale

if size(rgbImg, 3) == 3
    grayImg = rgb2gray(rgbImg);
else
    grayImg = rgbImg;
end

grayImg = im2double(grayImg);

%% Generate unique image identifier

sourceName = files(imageIndex).name;

[~, sourceStem, ~] = fileparts(sourceName);

fprintf('Processing image %d: %s\n', imageIndex, sourceName);

%% Image information

[rows, cols] = size(grayImg);

fprintf('Image: %s\n', sourceName);
fprintf('Image dimensions: %d x %d\n', rows, cols);
fprintf('Minimum intensity: %.4f\n', min(grayImg(:)));
fprintf('Maximum intensity: %.4f\n', max(grayImg(:)));
fprintf('Mean intensity: %.4f\n', mean(grayImg(:)));
fprintf('Standard deviation: %.4f\n', std(grayImg(:)));

%% Display image and histogram (selected images only)

if showFigures

    figure('Name', 'Step 1 - Image Analysis');

    subplot(2,2,1);
    imshow(rgbImg);
    title('Input Image');

    subplot(2,2,2);
    imshow(grayImg);
    title('Grayscale Image');

    subplot(2,2,3);
    imhist(grayImg);
    title('Intensity Histogram');

    subplot(2,2,4);
    plot(grayImg(round(rows/2), :));
    title('Horizontal Intensity Profile');
    xlabel('Pixel Position');
    ylabel('Intensity');
    grid on;

end

%% Save data for other steps

save(fullfile(outputFolder, ...
    [sourceStem '_analysis_data.mat']), ...
    'rgbImg', 'grayImg', 'rows', 'cols', ...
    'sourceName', 'sourceStem');

disp('Step 1 completed.');
