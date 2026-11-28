
clc;
close all;

%% Project root

projectRoot = fileparts(mfilename('fullpath'));

%% List of all methodology scripts

steps = {
    'Member_1/Step_1_Acquisition_Analysis/analyse_images.m'
    'Member_1/Step_2_LTI_System/lti_system.m'
    'Member_1/Step_3_Z_Transform/z_transform_analysis.m'
    'Member_1/Step_4_Sampling_Nyquist/sampling_analysis.m'

    'Member_2/Step_5_Resampling/resampling.m'
    'Member_2/Step_6_FIR_Design/fir_design.m'
    'Member_2/Step_7_Apply_Decide/apply_decide.m'
    'Member_2/Step_8_Image_Results/image_results.m'
};

%% Execute all steps

for i = 1:length(steps)

    scriptPath = fullfile(projectRoot, steps{i});

    if ~isfile(scriptPath)
        error('Missing file: %s', scriptPath);
    end

    fprintf('\n====================================\n');
    fprintf('Running Methodology Step %d\n', i);
    fprintf('====================================\n');

    run(scriptPath);

end

fprintf('\n====================================\n');
disp('ALL EIGHT METHODOLOGY STEPS COMPLETED!');
fprintf('====================================\n');