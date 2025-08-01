%% function for multilevel+ watershed 

function tumor_mask_smoothed=multilevel_watershed_function(resized)
    % Multilevel Thresholding -otsu's method
    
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
    
    
    %% Watershed Segmentation After Thresholding
    
    % Foreground markers (tumor regions)  
    foreground_markers = imerode(tumor_mask, strel('disk', 5)); 
    
    % Background markers (non-tumor regions)  
    background_markers = imdilate(~tumor_mask, strel('disk', 10));  
    background_markers = background_markers & ~tumor_mask;  % Ensure no overlap 
    Distance = -bwdist(~tumor_mask);  
    Distance = imimposemin(Distance, foreground_markers | background_markers);  % Force minima at markers 
    L = watershed(Distance);  
    tumor_ws = (L > 1) & tumor_mask;  % Keep only tumor regions
    
    % figure;
    % imshow(tumor_ws)
    % title("after watershed");
    
    
    
    %% Morphological Operations
    % Fill small holes in tumor region
    tumor_mask_filled = imfill(tumor_ws, 'holes');
    % Remove small noise pixels
    tumor_mask_clean = bwareaopen(tumor_mask_filled, 75);
    % Smooth boundaries
    se_disk = strel('disk', 2);
    % tumor_mask_smoothed = imopen(tumor_mask_clean, se_disk);
    tumor_mask_smoothed = imclose(tumor_mask_clean, se_disk);
    %tumor_mask_smoothed = imreconstruct(imopen(tumor_mask_clean, se_disk), tumor_mask_clean); 
    
    
    % figure;
    % imshow(tumor_mask_smoothed);
    % title('After Noise Removal & Smoothing');
    
    
    %% Visualize Results
    figure;
    subplot(1,3,1)
    imshow(tumor_mask);
    title('Original Thresholded Tumor');
    subplot(1,3,2)
    imshow(tumor_ws);
    title("after watershed");
    subplot(1,3,3)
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