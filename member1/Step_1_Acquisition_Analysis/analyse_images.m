clc;
clear;
close all;
% Project paths
projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));
inputFolder = fullfile(projectRoot, ...
    'input_images', 'degraded_images');
outputFolder = fullfile(projectRoot, ...
    'results', 'intermediate');
if ~isfolder(outputFolder)
    mkdir(outputFolder);
end
% Load first degraded image
files = dir(fullfile(inputFolder, '*.png'));
if isempty(files)
    error('No degraded PNG images found!');
end
rgbImg = imread(fullfile(inputFolder, files(1).name));
% Convert to grayscale
if size(rgbImg, 3) == 3
    grayImg = rgb2gray(rgbImg);
else
    grayImg = rgbImg;
end
grayImg = im2double(grayImg);
% Image information
[rows, cols] = size(grayImg);
fprintf('Image: %s\n', files(1).name);
fprintf('Image dimensions: %d x %d\n', rows, cols);
fprintf('Minimum intensity: %.4f\n', min(grayImg(:)));
fprintf('Maximum intensity: %.4f\n', max(grayImg(:)));
fprintf('Mean intensity: %.4f\n', mean(grayImg(:)));
fprintf('Standard deviation: %.4f\n', std(grayImg(:)));
% Display image and histogram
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
% Save data for other steps
save(fullfile(outputFolder, 'analysis_data.mat'), ...
    'rgbImg', 'grayImg', 'rows', 'cols');
disp('Step 1 completed.');
