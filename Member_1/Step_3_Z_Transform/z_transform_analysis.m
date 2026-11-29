
% Project paths
projectRoot = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));
dataFolder = fullfile(projectRoot, 'results', 'intermediate');
load(fullfile(dataFolder, 'lti_data.mat'));
% Transfer function coefficients
b = h;
a = 1;
fprintf('Transfer function:\n');
fprintf('H(z) = 0.25 + 0.5z^(-1) + 0.25z^(-2)\n');
% Calculate zeros and poles
zeros_H = roots(b);
poles_H = roots(a);
disp('Zeros:');
disp(zeros_H);
disp('Poles from the reduced denominator:');
disp(poles_H);
% Frequency response
[H, w] = freqz(b, a, 512);
magnitude = abs(H);
phase = angle(H);

if showFigures
    figure('Name', 'Step 3 - Z Transform Analysis');
    subplot(2,2,1);
    plot(w/pi, magnitude);
    title('Magnitude Response');
    xlabel('Normalized Frequency');
    ylabel('|H(e^{j\omega})');
    grid on;
    subplot(2,2,2);
    plot(w/pi, 20*log10(magnitude + eps));
    title('Magnitude Response in dB');
    xlabel('Normalized Frequency');
    ylabel('Magnitude (dB)');
    grid on;
    subplot(2,2,3);
    plot(w/pi, phase);
    title('Phase Response');
    xlabel('Normalized Frequency');
    ylabel('Phase (radians)');
    grid on;
    subplot(2,2,4);
    zplane(b, a);
    title('Pole-Zero Plot');
    disp('Step 3 completed.');
end