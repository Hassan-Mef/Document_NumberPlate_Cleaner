
%% Project paths

% Script location:
% methodology/Step_2_LTI/lti_system.m

projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));

dataFolder = fullfile(projectRoot, ...
    'results', 'intermediate');

%% Load current image data

analysisFile = fullfile(dataFolder, ...
    [sourceStem '_analysis_data.mat']);

if ~isfile(analysisFile)
    error('Analysis data not found: %s', analysisFile);
end

load(analysisFile, 'grayImg', 'sourceName', 'sourceStem');

fprintf('LTI processing: %s\n', sourceName);

%% Define 1D impulse response

h = [1 2 1] / 4;

%% Construct 2D impulse response

kernel = h' * h;

disp('2D Impulse Response:');
disp(kernel);

%% Apply convolution

ltiImg = conv2(grayImg, kernel, 'same');

%% Demonstrate linearity

x1 = rand(size(grayImg));
x2 = rand(size(grayImg));

a = 2;
b = 3;

y_combined = conv2(a*x1 + b*x2, kernel, 'same');

y_separate = a*conv2(x1, kernel, 'same') + ...
             b*conv2(x2, kernel, 'same');

linearityError = max(abs(y_combined(:) - y_separate(:)));

fprintf('Linearity error: %.12f\n', linearityError);

%% Display results

if showFigures

    figure('Name', 'Step 2 - LTI System');

    subplot(1,3,1);
    imshow(grayImg);
    title('Input Image');

    subplot(1,3,2);
    imshow(kernel, []);
    title('Impulse Response');

    subplot(1,3,3);
    imshow(ltiImg);
    title('Convolution Output');

end

%% Save current image data

save(fullfile(dataFolder, ...
    [sourceStem '_lti_data.mat']), ...
    'h', 'kernel', 'ltiImg', 'linearityError', ...
    'sourceName', 'sourceStem');

disp('Step 2 completed.');
