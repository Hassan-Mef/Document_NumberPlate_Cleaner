
clc;
close all;

%% Project root

projectRoot = fileparts(mfilename('fullpath'));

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

%% Execute all steps

for stepIndex = 1:length(methodologyScripts)

    currentScript = fullfile(projectRoot, ...
        methodologyScripts{stepIndex});

    fprintf('\n====================================\n');
    fprintf('Running Methodology Step %d\n', stepIndex);
    fprintf('====================================\n');

    if ~isfile(currentScript)
        error('Missing file: %s', currentScript);
    end

    run(currentScript);

end

fprintf('\n====================================\n');
disp('ALL EIGHT METHODOLOGY STEPS COMPLETED!');
fprintf('====================================\n');
