
% Project paths
projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));
dataFolder = fullfile(projectRoot, 'results', 'intermediate');
load(fullfile(dataFolder, 'analysis_data.mat'));
% Sampling factor
D = 4;
% Direct downsampling
downsampled = grayImg(1:D:end, 1:D:end);
% Anti-aliasing filter
h = [1 2 1] / 4;
kernel = h' * h;
filteredImg = conv2(grayImg, kernel, 'same');
% Downsampling after filtering
antiAliased = filteredImg(1:D:end, 1:D:end);
% Display results

if showFigures
    figure('Name', 'Step 4 - Sampling and Nyquist');
    subplot(1,3,1);
    imshow(grayImg);
    title('Original Image');
    subplot(1,3,2);
    imshow(downsampled);
    title('Direct Downsampling');
    subplot(1,3,3);
    imshow(antiAliased);
    title('Filtered Downsampling');
end
% Save results
save(fullfile(dataFolder, 'sampling_data.mat'), ...
    'downsampled', 'antiAliased', 'D');
disp('Step 4 completed.');
