clc;
clearvars;
close all;
%% select the MRI file
[file, path] = uigetfile({'*.tif;*.png;*.jpg;*.jpeg', 'Image Files (*.tif, *.png, *.jpg, *.jpeg)'}, ...
    'Select the MRI Image');
if isequal(file, 0)
    disp('User canceled the operation. Exiting...');
    return;
end
img = imread(fullfile(path, file));

%select the corresponding mask file
[mask_file, mask_path] = uigetfile({'*.tif;*.png;*.jpg;*.jpeg', 'Image Files (*.tif, *.png, *.jpg, *.jpeg)'}, ...
    'Select the Mask Image');
if isequal(mask_file, 0)
    disp('User canceled the operation. Exiting...');
    return;
end
mask = imread(fullfile(mask_path, mask_file));

figure;

subplot(1,2,1)
imshow(img);
title("Input MRI Image");
subplot(1,2,2)
imshow(mask);
title("Input Mask");

%% Preprocessing
%% convering to gray scale
if size(img, 3) == 3
    img_gray = colouredToGray(img);
else
    img_gray = img;
end
figure()
imshow(img_gray)
title("Gray scaled image");

%% Skull stripping
% Thresholding with adjusted value
brain_mask = img_gray > 20; % Adjusted threshold for better brain isolation

% Fill holes in the binary mask
brain_mask = imfill_manual(brain_mask); % 'holes'

% Define structuring element for erosion
r = 18; % Adjusted for finer control
se = strel('disk', r);

% Erode to remove outer non-brain tissue
brain_mask = imerode_manual(brain_mask, se);

% Apply mask to isolate brain
img_brain = image_multiply(img_gray, brain_mask);

figure;
imshow(img_brain)
title("Skull stripped image");

%% noise reducing using high pass gaussian filter
H = padarray(2, [2 2]) - fspecial('gaussian', [5 5], 2);
img_sharpend=imfilter_manual(img_brain,H);
%img_sharpend = double(img_sharpend); % Convert to double for compatibility
figure;
imshow(img_sharpend);
title("sharpend image")

%% noise reduction using median filter
img_filtered = medfilt2_manual(img_brain, [3 3]);
figure;
imshow(img_filtered);
title("median filtered image");

%% intensity normalization
img_normalized = double(img_filtered) / max(double(img_filtered(:)));
figure;
imshow(img_normalized);
title("normalized image");
%checking if normalization worked or not
% disp('After normalization:');
% disp(['Min value: ', num2str(min(img_normalized(:)))]);
% disp(['Max value: ', num2str(max(img_normalized(:)))]);

%% contrust enhancement
img_enhanced = adapthisteq_manual(img_normalized,[8 8],0.001);
figure;
imshow(img_enhanced)
title("contrust enhanced image");

%% resizing image
targetSize = [224 224]; % Adjust as needed
img_resized = man_resize(img_enhanced, targetSize);
mask_resized = man_resize(mask, targetSize);
%disp(class(img_resized))
%img_resized=double(img_resized);
figure()
imshow(img_resized)
title("resized image");
figure()
imshow(mask_resized)

                                                               %% Manual Implementation of Functions %%
                                                          %% For Converting a colour image to grayscale %%
 
function [gray_img] = colouredToGray(img)
      
       R=img(:, :, 1);
       G=img(:, :, 2);
       B=img(:, :, 3);

      % Getting number of rows in M and number of column in N of RGB image matrix 
     
      [M, N, ~]=size(img);

     % creating a new 2-d matrix 

     gray_img=zeros(M, N, 'uint8');

     % calculating grayscale values

     for i=1:M
         for j=1:N
               gray_img(i, j)=(R(i, j)*0.2989)+(G(i, j)*0.5870)+(B(i, j)*0.114);
              end
     end
end
                                                              %% Manual Resize Function %%
function img_out = man_resize(img_in, targetSize)
    % Manually resizing an image using nearest-neighbor interpolation
   

  
    [inHeight, inWidth, inChannels] = size(img_in);
    outHeight = targetSize(1);
    outWidth = targetSize(2);

    
    scaleY = inHeight / outHeight;
    scaleX = inWidth / outWidth;

    % Initializing output image
    img_out = zeros(outHeight, outWidth, inChannels, class(img_in));

    for y = 1:outHeight
        for x = 1:outWidth
            % Finding corresponding pixel in input image
            srcY = min(inHeight, max(1, round((y - 0.5) * scaleY + 0.5)));
            srcX = min(inWidth, max(1, round((x - 0.5) * scaleX + 0.5)));
            img_out(y, x, :) = img_in(srcY, srcX, :);
        end
    end
end
                                                            %% Implementation of Imfill function %%
function filled_img = imfill_manual(binary_img)
    % Ensuring input is logical
    binary_img = logical(binary_img);
    
  
    [rows, cols] = size(binary_img);
    
    padded_img = padarray(binary_img, [1 1], 0);
    
    % Initializing a marker image for the flood fill, starting from the border
    marker = false(size(padded_img));
    
    % Setting the marker pixels on the border
    marker(1,:) = ~padded_img(1,:);
    marker(end,:) = ~padded_img(end,:);
    marker(:,1) = ~padded_img(:,1);
    marker(:,end) = ~padded_img(:,end);
    
    
    se = strel('diamond',1);
    
   
    prev_marker = marker;
    while true
        
        dilated_marker = imdilate(marker, se);
        
        marker = dilated_marker & ~padded_img;
       
        if isequal(marker, prev_marker)
            break;
        end
        prev_marker = marker;
    end
    
  
    filled_padded = padded_img | ~marker;
    

    filled_img = filled_padded(2:end-1, 2:end-1);
end
                                                                %% Implementation of Imerode function %%
function eroded_img = imerode_manual(binary_img, se)
    
    binary_img = logical(binary_img);
    
    % Converting the structuring element to logical
    se = getnhood(strel(se)); 
    [se_rows, se_cols] = size(se);
    
    
    pad_row = floor(se_rows / 2);
    pad_col = floor(se_cols / 2);
    
   
    padded_img = padarray(binary_img, [pad_row pad_col], 1);
    
  
    [rows, cols] = size(binary_img);
    eroded_img = true(rows, cols);
    
    for r = 1:rows
        for c = 1:cols
            % Extracting neighborhood region
            region = padded_img(r:r+se_rows-1, c:c+se_cols-1);
            % Checking if structuring element fits completely
            if all(region(se))
                eroded_img(r,c) = 1;
            else
                eroded_img(r,c) = 0;
            end
        end
    end
end
                                                        %% Implementation of Immultiply Function %%

function out = image_multiply(img1, img2)
    % Converting both images to double in [0,1] range
    img1 = im2double(img1);
    img2 = im2double(img2);
    
    % Verifying sizes match
    if ~isequal(size(img1), size(img2))
        error('Images must be the same size');
    end
    
    % Performing multiplication and clip to valid range
    out = img1 .* img2;
    out = min(max(out, 0), 1); % Clamp to [0,1]
end
                                                            %% Implementation of Imfilter Function %%
function output = imfilter_manual(image, filter)
    
    image = double(image);
    [img_rows, img_cols] = size(image);
    [f_rows, f_cols] = size(filter);
    
    % Flipping the filter (for convolution)
    filter = rot90(filter, 2);
    
    
    pad_row = floor(f_rows/2);
    pad_col = floor(f_cols/2);
    
    
    padded_img = padarray(image, [pad_row, pad_col], 0, 'both');
    
    
    output = zeros(img_rows, img_cols);
    
    for r = 1:img_rows
        for c = 1:img_cols
            % Extract region of interest (ROI) from padded image
            region = padded_img(r:r+f_rows-1, c:c+f_cols-1);
            % Multiply filter with region and sum it up
            value = sum(sum(region .* filter));
            % Set the output pixel
            output(r,c) = value;
        end
    end
    
   
end
                                                                %% Implementation of median filter %%
function output = medfilt2_manual(image, window_size)
    
    image = double(image);
    [rows, cols] = size(image);
    
    if numel(window_size) == 1
        w_rows = window_size;
        w_cols = window_size;
    else
        w_rows = window_size(1);
        w_cols = window_size(2);
    end
    
 
    pad_row = floor(w_rows/2);
    pad_col = floor(w_cols/2);
    
  
    padded_img = padarray(image, [pad_row, pad_col], 'symmetric');
    
    
    output = zeros(rows, cols);
    

    for r = 1:rows
        for c = 1:cols
            % Extract neighborhood window
            window = padded_img(r:r+w_rows-1, c:c+w_cols-1);
            % Compute median of window
            output(r,c) = median(window(:));
        end
    end
    
    % Convert output back to original data type (optional)
    % output = cast(output, class(image));
end
                                                                     %% Implementation of Adapthisteq manually %%
function output = adapthisteq_manual(image, tileSize, clipLimit)
    % Converting to double in range [0,1]
    image = im2double(image);
    [rows, cols] = size(image);
    
   
    if nargin < 2
        tileSize = [8 8];
    end
    if nargin < 3
        clipLimit = 0.01; 
    end
    
  
    nTilesRow = ceil(rows / tileSize(1));
    nTilesCol = ceil(cols / tileSize(2));
    
    % Initializing mapping for each tile
    mappings = cell(nTilesRow, nTilesCol);
    
   
    padRows = nTilesRow * tileSize(1) - rows;
    padCols = nTilesCol * tileSize(2) - cols;
    padded_img = padarray(image, [padRows, padCols], 'replicate', 'post');
    

    for i = 1:nTilesRow
        for j = 1:nTilesCol
            
            rowStart = (i-1)*tileSize(1)+1;
            rowEnd = i*tileSize(1);
            colStart = (j-1)*tileSize(2)+1;
            colEnd = j*tileSize(2);
            tile = padded_img(rowStart:rowEnd, colStart:colEnd);
            
            % Computing histogram
            [counts, bins] = imhist(tile, 256);
            % Clipping histogram
            clipLimitCounts = clipLimit * numel(tile);
            excess = counts - clipLimitCounts;
            excess(excess < 0) = 0;
            totalExcess = sum(excess);
            counts = counts - excess;
            counts = counts + totalExcess / 256; % Redistribute
            
            % Computing CDF (cumulative sum)
            cdf = cumsum(counts) / sum(counts);
            % Mapping function
            mappings{i,j} = cdf;
        end
    end
    
    % Interpolating between tiles
    output = zeros(rows, cols);
    for r = 1:rows
        for c = 1:cols
            % Finding surrounding tiles
            i = min(floor((r-1)/tileSize(1))+1, nTilesRow);
            j = min(floor((c-1)/tileSize(2))+1, nTilesCol);
            
            % Positioning inside tile
            r_frac = mod(r-1, tileSize(1)) / tileSize(1);
            c_frac = mod(c-1, tileSize(2)) / tileSize(2);
            
            % Get mappings for nearby tiles
            map00 = mappings{i,j};
            map10 = mappings{min(i+1,nTilesRow),j};
            map01 = mappings{i,min(j+1,nTilesCol)};
            map11 = mappings{min(i+1,nTilesRow),min(j+1,nTilesCol)};
            
            % Pixel value bin
            val = round(image(r,c) * 255) + 1;
            
            % Interpolating mapping
            val00 = map00(val);
            val10 = map10(val);
            val01 = map01(val);
            val11 = map11(val);
            
            val_interp = (1-r_frac)*(1-c_frac)*val00 + ...
                         r_frac*(1-c_frac)*val10 + ...
                         (1-r_frac)*c_frac*val01 + ...
                         r_frac*c_frac*val11;
                     
            output(r,c) = val_interp;
        end
    end
end
                                                                  %% End of Preprocessing %%
%% choosing for which combination to work with

choice = menu('Choose an algorithm:', ...
    'Multi-level Thresholding', ...
    'Multi-level Thresholding + Watershed Algorithm', ...
    'Fuzzy C-means Clustering', ...
    'K-means Clustering', ...
    'Fuzzy C + Watershed Algorithm', ...
    'K-means + Watershed Algorithm');
if choice ==1
    tumor_mask_smoothed= multilevel_function(img_resized);
elseif choice ==2
    tumor_mask_smoothed= multilevel_watershed_function(img_resized);
elseif choice ==3
    tumor_mask_smoothed= fuzzyc_function(img_resized);
elseif choice ==4
    tumor_mask_smoothed=kmeans_function(img_resized);
elseif choice ==5
    tumor_mask_smoothed=fuzzyc_watershed_function(img_resized);
elseif choice ==6
    tumor_mask_smoothed=kmeans_watershed_function(img_resized);
else
    disp("wrong choice");
end


%% calculation of efficiency

% Calculate Dice Coefficient(overlap between predicted and ground truth)
gt_mask = imbinarize(mask_resized);
pred_mask = tumor_mask_smoothed;

dice_score = 2 * nnz(gt_mask & pred_mask) / (nnz(gt_mask) + nnz(pred_mask));
disp(['Dice Score: ', num2str(dice_score)]);

% Jaccard index(IOU--the ratio of intersection to union of predicted and ground truth)
jaccard_score = nnz(gt_mask & pred_mask) / nnz(gt_mask | pred_mask);
disp(['Jaccard Index: ', num2str(jaccard_score)]);

% Sensitivity--the proportion of true tumor pixels correctly identified
sensitivity = nnz(gt_mask & pred_mask) / nnz(gt_mask);
disp(['Sensitivity: ', num2str(sensitivity)]);

run_python_script();

output = imread("F:\A(N & R)\3-1\Project\EEE 312\Project\final\predict\tumor_image.jpg");
figure;
imshow(output);
title('After Detection')