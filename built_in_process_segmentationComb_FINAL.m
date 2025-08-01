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

%% Converting to grayscale
if size(img, 3) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end
% figure()
% imshow(img_gray)
% title("Gray scaled image");


%% Skull stripping
brain_mask = img_gray > 20;
brain_mask = imfill(brain_mask, 'holes');
r = 18;
se = strel('disk', r);
brain_mask = imerode(brain_mask, se);
img_brain = immultiply(img_gray, brain_mask);
% figure;
% imshow(img_brain)
% title("Skull stripped image");

%% noise reduction using low pass gaussian filter
img_updated = imgaussfilt(img_brain, 2);
% figure;
% imshow(img_updated)
% title("nosie reducted image")


% Noise reduction using median filter
img_filtered = medfilt2(img_updated, [3 3]);
% figure;
% imshow(img_filtered);
% title("noise filtered image");

% %% Noise reduction using high-pass Gaussian filter
% H = padarray(2, [2 2]) - fspecial('gaussian', [5 5], 2);
% img_sharpened = imfilter(img_updated, H);
% figure;
% imshow(img_sharpened);
% title("Sharpened image");

%% Intensity normalization
img_normalized = double(img_filtered) / max(double(img_filtered(:)));
% figure;
% imshow(img_normalized);
% title("Normalized image");


%% Contrast enhancement
img_enhanced = adapthisteq(img_normalized, 'ClipLimit', 0.001, 'NumTiles', [8 8]);
% figure;
% imshow(img_enhanced)
% title("Contrast enhanced image");


%% Resizing image
targetSize = [224 224];
img_resized = imresize(img_enhanced, targetSize);
mask_resized = imresize(mask, targetSize);

% figure;
% subplot(1,2,1)
% imshow(img_resized)
% title("Resized image");
% subplot(1,2,2)
% imshow(mask_resized)
% title("Resized mask");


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