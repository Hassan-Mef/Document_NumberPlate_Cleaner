
function filtered_img = gaussian_filter(input_img)

    % Apply Gaussian smoothing
    sigma = 1.2;

    filtered_img = imgaussfilt(input_img, sigma);

end
