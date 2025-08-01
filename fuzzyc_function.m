
function tumor_mask_smoothed = fuzzyc_function(resized)

    %% Fuzzy C-Means Clustering
    %num_clusters=input('Enter number of clusters: ');
    num_clusters = 6 ; % Tumor, background, other tissues
    [centers, U] = fcm(resized(:), num_clusters, [2.5 ; 100; 1e-5; 0]);
    %get image dimentions
    [height, width] = size(resized);
    % Reshape membership matrix to image dimensions
    U = reshape(U, [num_clusters, height , width ]);
    % Select tumor cluster (highest intensity, adjust if needed)
    [~, tumor_idx] = max(centers); % Assume highest intensity is tumor
    tumor_fuzzy = squeeze(U(tumor_idx, :, :)) > 0.5; % Threshold membership at 0.5
    
    % figure;
    % imshow(tumor_fuzzy);
    % title("fuzzy C");
    
    
    
    %% Morphological Operations
    % Fill small holes in tumor region
    tumor_mask_filled = imfill(tumor_fuzzy, 'holes');
    % Remove small noise pixels
    tumor_mask_clean = bwareaopen(tumor_mask_filled, 75);
    % Smooth boundaries
    se_disk = strel('disk', 2);
    tumor_mask_smoothed = imclose(tumor_mask_clean, se_disk);
    %tumor_mask_smoothed = imreconstruct(imopen(tumor_mask_clean, se_disk), tumor_mask_clean); 
    
    % figure;
    % imshow(tumor_mask_smoothed);
    % title('After Morphological operation');
    
    %% Visualize Results
    
    figure;
    subplot(1,2,1)
    imshow(tumor_fuzzy);
    title("after performing K-means");
    %set(gca, 'Position', [0.05, 0.1, 0.25, 0.8]);
    subplot(1,2,2)
    imshow(tumor_mask_smoothed);
    title('After final Morphological operation');
    %set(gca, 'Position', [0.35, 0.1, 0.25, 0.8]);
    
    % Overlay final mask on original image
    fh = figure;
    imshow(resized);
    hold on;
    visboundaries(tumor_mask_smoothed, 'Color', 'r', 'LineWidth', 1);
    title('Tumor Boundary Overlay');
    hold off;
    %set(gca, 'Position', [0.65, 0.1, 0.25, 0.8]);

    saveas(fh, 'tumor_image.jpg');

    img_data = imread('tumor_image.jpg');
    crop = imcrop(img_data, [113.5 42.5 281 278]); % [x_min x_max y_min y_max]
    contrast_image = imadjust(rgb2gray(crop));
    resized_image = imresize(contrast_image, [512, 512]);
    imwrite(resized_image, 'tumor_image.jpg')

end