
function gray_img = grayscale(input_img)

    % Convert RGB image to grayscale
    if size(input_img, 3) == 3
        gray_img = rgb2gray(input_img);
    else
        gray_img = input_img;
    end

end
