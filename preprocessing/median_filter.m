
function filtered_img = median_filter(input_img)

    % Apply 3x3 median filter
    filtered_img = medfilt2(input_img, [3 3]);

end
