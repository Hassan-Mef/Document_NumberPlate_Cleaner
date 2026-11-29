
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

%% Save final image

% Generate a unique output filename
outputName = sprintf('plate_%03d_final.png', imageIndex);

% Save final enhanced image
imwrite(finalImg, fullfile(finalFolder, outputName));

fprintf('Saved final image: %s\n', outputName);

disp('Final enhanced image saved successfully.');
disp('Step 8 completed.');
