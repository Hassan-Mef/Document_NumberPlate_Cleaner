
clc;
close all;

%% Project root

projectRoot = fileparts(mfilename('fullpath'));

%% Input folder

inputFolder = fullfile(projectRoot, 'input_images', 'degraded_images');

if ~isfolder(inputFolder)
    error('Input folder does not exist: %s', inputFolder);
end

imageFiles = dir(fullfile(inputFolder, '*.png'));

if isempty(imageFiles)
    error('No PNG images found in the degraded_images folder!');
end

numImages = length(imageFiles);

fprintf('Total images found: %d\n', numImages);

%% Randomly select 3 images for visualization

rng('shuffle');

displayImages = randperm(numImages, min(3, numImages));

fprintf('\nImages selected for visualization: ');
disp(displayImages);

%% Methodology scripts

methodologyScripts = {
    'Member_1/Step_1_Acquisition_Analysis/analyse_images.m'
    'Member_1/Step_2_LTI_System/lti_system.m'
    'Member_1/Step_3_Z_Transform/z_transform_analysis.m'
    'Member_1/Step_4_Sampling_Nyquist/sampling_analysis.m'

    'Member_2/Step_5_Resampling/resampling.m'
    'Member_2/Step_6_FIR_Design/fir_design.m'
    'Member_2/Step_7_Apply_Decide/apply_decide.m'
    'Member_2/Step_8_Image_Results/image_results.m'
};

%% Process every image

for imageIndex = 1:numImages

    % Display figures only for the randomly selected images
    showFigures = ismember(imageIndex, displayImages);

    fprintf('\n');
    fprintf('########################################\n');
    fprintf('PROCESSING IMAGE %d OF %d\n', imageIndex, numImages);
    fprintf('Image: %s\n', imageFiles(imageIndex).name);
    fprintf('########################################\n');

    %% Execute all eight methodology steps

    for pipelineStepIndex = 1:length(methodologyScripts)

        currentScript = fullfile(projectRoot, ...
            methodologyScripts{pipelineStepIndex});

        if ~isfile(currentScript)
            error('Missing file: %s', currentScript);
        end

        fprintf('\nRunning Methodology Step %d\n', ...
            pipelineStepIndex);

        run(currentScript);

    end

    fprintf('\nImage %d completed successfully!\n', imageIndex);

    %% Review selected image figures

    if showFigures

        fprintf('\n');
        fprintf('Displaying figures for image %d.\n', imageIndex);
        fprintf('Press any key in MATLAB to continue...\n');

        pause;

        close all;

    end

end

%% Final completion message

fprintf('\n====================================\n');
fprintf('ALL %d IMAGES PROCESSED SUCCESSFULLY!\n', numImages);
fprintf('====================================\n');
