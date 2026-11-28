
clc;
clear;
close all;

%% Project paths

projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, 'results', 'intermediate');

finalFolder = fullfile(projectRoot, 'results', 'final');

if ~isfolder(finalFolder)
    mkdir(finalFolder);
end

%% Load previous results

load(fullfile(dataFolder, 'analysis_data.mat'));
load(fullfile(dataFolder, 'comparison_data.mat'));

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

%% Save final image

imwrite(finalImg, fullfile(finalFolder, 'final_enhanced.png'));

disp('Final enhanced image saved successfully.');
disp('Step 8 completed.');