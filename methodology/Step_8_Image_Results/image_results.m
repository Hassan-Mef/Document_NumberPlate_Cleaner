
%% Project paths

% Script location:
% methodology/Step_8_Image_Results/image_results.m

projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

finalFolder = fullfile(projectRoot, ...
    'results', 'final');

if ~isfolder(finalFolder)
    mkdir(finalFolder);
end

%% Load current image data

analysisFile = fullfile(dataFolder, ...
    [sourceStem '_analysis_data.mat']);

comparisonFile = fullfile(dataFolder, ...
    [sourceStem '_comparison_data.mat']);

if ~isfile(analysisFile) || ~isfile(comparisonFile)
    error('Required data files not found for %s', sourceName);
end

load(analysisFile, 'rgbImg', 'grayImg');
load(comparisonFile, 'selectedImg');

fprintf('Final image enhancement: %s\n', sourceName);

%% Final contrast enhancement

minValue = min(selectedImg(:));
maxValue = max(selectedImg(:));

if maxValue > minValue

    finalImg = (selectedImg - minValue) / ...
               (maxValue - minValue);

else

    finalImg = selectedImg;

end

%% Display final comparison

if showFigures

    figure('Name', 'Step 8 - Final Image Result');

    subplot(1,3,1);
    imshow(rgbImg);
    title('Original RGB Image');

    subplot(1,3,2);
    imshow(grayImg);
    title('Degraded Grayscale Image');

    subplot(1,3,3);
    imshow(finalImg);
    title('Final Enhanced Image');

end

%% Save final image using original image identifier

outputName = [sourceStem '_final.png'];

imwrite(finalImg, fullfile(finalFolder, outputName));

fprintf('Saved final image: %s\n', outputName);

disp('Final enhanced image saved successfully.');
disp('Step 8 completed.');
