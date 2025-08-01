%% function for multilevel thresholding

function tumor_mask_smoothed=multilevel_function(resized)

    %% Multilevel Thresholding -otsu's method
    
    % Convert preprocessed image to 8-bit
    img_8bit = im2uint8(resized);
    
    % Set number of thresholds
    num_thresholds = 3;
    thresholds = multithresh(img_8bit, num_thresholds);
    
    % Quantize image into regions
    segmented = imquantize(img_8bit, thresholds);
    
    % Extract tumor region (brightest class)
    tumor_mask = segmented == max(segmented(:));
    
    % figure;
    % imshow(tumor_mask)
    % title("After thresholding");
    
    
    %% Morphological Operations
    % Fill small holes in tumor region
    tumor_mask_filled = imfill(tumor_mask, 'holes');
    % Remove small noise pixels
    tumor_mask_clean = bwareaopen(tumor_mask_filled, 100);
    % Smooth boundaries
    se_disk = strel('disk', 2);
    tumor_mask_smoothed = imclose(tumor_mask_clean, se_disk);
    
    % figure;
    % imshow(tumor_mask_smoothed);
    % title('After Noise Removal & Smoothing');
    
    
    %% Visualize Results
    figure;
    subplot(1,2,1)
    imshow(tumor_mask);
    title('Original Thresholded Tumor');
    subplot(1,2,2)
    imshow(tumor_mask_smoothed);
    title('After Noise Removal & Smoothing');
    
    
    % Overlay final mask on original image
    fh = figure;
    imshow(resized);
    hold on;
    visboundaries(tumor_mask_smoothed, 'Color', 'r', 'LineWidth', 1);
    title('Tumor Boundary Overlay');
    hold off;

    saveas(fh, 'tumor_image.jpg');

    img_data = imread('tumor_image.jpg');
    crop = imcrop(img_data, [113.5 42.5 281 278]); % [x_min x_max y_min y_max]
    contrast_image = imadjust(rgb2gray(crop));
    resized_image = imresize(contrast_image, [512, 512]);
    imwrite(resized_image, 'tumor_image.jpg')
    
 end