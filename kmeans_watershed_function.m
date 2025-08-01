
function tumor_mask_smoothed = kmeans_watershed_function(resized)

    %% K-means Segmentation
    % Reshape the image into a 2D array for K-means
    pixelValues = double(reshape(resized, [], 1));
    
    % Perform K-means clustering (3 clusters as a starting point)
    %numClusters = input('Enter the number of clusters: ');
    numClusters = 5;
    [idx, centroids] = kmeans(pixelValues, numClusters, 'MaxIter', 100, 'Replicates', 10);
    
    % Reshape the cluster indices back to the image dimensions
    segmentedImage = reshape(idx, size(resized, 1), size(resized, 2));
    
    % Identify the tumor cluster (assuming tumor has the highest intensity centroid)
    [~, tumorClusterIdx] = max(centroids);
    tumor_means = segmentedImage == tumorClusterIdx;
    
    % figure;
    % imshow(tumor_means);
    % title("K-means segmented image")
    
    
    %% Watershed Segmentation After Thresholding
    
    % Foreground markers (tumor regions)  
    foreground_markers = imerode(tumor_means, strel('disk', 5)); 
    
    % Background markers (non-tumor regions)  
    background_markers = imdilate(~tumor_means, strel('disk', 10));  
    background_markers = background_markers & ~tumor_means;  % Ensure no overlap 
    Distance = -bwdist(~tumor_means);  
    Distance = imimposemin(Distance, foreground_markers | background_markers);  % Force minima at markers 
    L = watershed(Distance);  
    tumor_ws = (L > 1) & tumor_means;  % Keep only tumor regions
    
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
    tumor_mask_smoothed = imclose(tumor_mask_clean, se_disk);
    %tumor_mask_smoothed = imreconstruct(imopen(tumor_mask_clean, se_disk), tumor_mask_clean); 
    
    % figure;
    % imshow(tumor_mask_smoothed);
    % title('After Noise Removal & Smoothing');
    
    
    %% Visualize Results
    
    figure;
    subplot(1,3,1)
    imshow(tumor_means);
    title("after performing K-means");
    %set(gca, 'Position', [0.05, 0.1, 0.25, 0.8]);
    subplot(1,3,2)
    imshow(tumor_ws)
    title("After water-shedding ");
    subplot(1,3,3)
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
