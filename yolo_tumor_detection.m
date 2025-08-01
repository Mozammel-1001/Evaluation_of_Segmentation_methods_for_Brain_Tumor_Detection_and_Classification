function yolo_tumor_detection()
    % =============================================
    % YOLOv8 Tumor Detection - Final Solution
    % =============================================
    
    % 1. Configure Python Environment
    try
        % Set your Python path
        pythonPath = "C:\Users\mhfra\AppData\Local\Programs\Python\Python311\python.exe";  % UPDATE TO YOUR PYTHON PATH
        pyenv('Version', pythonPath);
        py.importlib.import_module('sys');
        disp('Python environment configured successfully');
    catch e
        error('Python setup failed: %s', e.message);
    end

    % 2. Define Paths
    modelPath = "C:\Users\mhfra\Downloads\Telegram Desktop\Dataset\Dataset\my_tumor_model.pt";  % Your YOLO model
    imagePath = "C:\Users\mhfra\Downloads\Telegram Desktop\Dataset\Dataset\dataset\images\val\930.jpg";  % Your image

    % 3. Verify image exists
    if ~isfile(imagePath)
        error('Image file not found: %s', imagePath);
    end
    
    % 4. Python Code with Simplified Return Type
    pyCode = [...
        'def run_yolo(model_path, img_path):', newline, ...
        '    try:', newline, ...
        '        from ultralytics import YOLO', newline, ...
        '        import cv2', newline, ...
        '        ', newline, ...
        '        # Load model and image', newline, ...
        '        model = YOLO(model_path)', newline, ...
        '        img = cv2.imread(img_path)', newline, ...
        '        ', newline, ...
        '        # Run prediction', newline, ...
        '        results = model.predict(img, conf=0.25)', newline, ...
        '        ', newline, ...
        '        # Get annotated image', newline, ...
        '        plotted_img = results[0].plot()', newline, ...
        '        ', newline, ...
        '        # Convert BGR to RGB', newline, ...
        '        return cv2.cvtColor(plotted_img, cv2.COLOR_BGR2RGB)', newline, ...
        '    except Exception as e:', newline, ...
        '        return f"Error: {str(e)}"', newline ...
        ];

    % Execute Python code
    pyrun(pyCode);
    
    % 5. Run detection and handle results
    try
        % Get Python result
        py_result = pyrun(sprintf('run_yolo(r"%s", r"%s")', modelPath, imagePath), 'result');
        
        % Check if we got an error string
        if isa(py_result, 'py.str')
            error(char(py_result));
        end
        
        % Convert numpy array to MATLAB image
        % Method 1: Using tolist() - works for all array sizes
        dims = int32(py.array.array('i', py_result.shape));
        py_list = py_result.tolist();
        
        % Convert to MATLAB array
        if numel(dims) == 3  % Color image (height, width, channels)
            img_data = zeros([dims(1), dims(2), dims(3)], 'uint8');
            for i = 1:dims(1)
                for j = 1:dims(2)
                    for k = 1:dims(3)
                        img_data(i, j, k) = py_list{i-1}{j-1}{k-1};
                    end
                end
            end
        else  % Grayscale image (height, width)
            img_data = zeros([dims(1), dims(2)], 'uint8');
            for i = 1:dims(1)
                for j = 1:dims(2)
                    img_data(i, j) = py_list{i-1}{j-1};
                end
            end
        end
        
        % 6. Display in MATLAB Figure
        figure('Name', 'Tumor Detection Results', 'NumberTitle', 'off', 'Color', 'w');
        imshow(img_data);
        title('YOLOv8 Tumor Detection', 'FontSize', 14);
        
        % Add success message
        annotation('textbox', [0.05, 0.05, 0.9, 0.05], 'String', ...
            'Detection completed successfully', ...
            'Color', 'green', 'FontWeight', 'bold', ...
            'EdgeColor', 'none', 'BackgroundColor', 'none');
        
        disp('===== Detection completed =====');
        
    catch e
        % Create error figure
        create_error_figure(e.message);
        disp(['Error: ' e.message]);
    end
end

function create_error_figure(err_msg)
    fig = figure('Name', 'Processing Error', 'NumberTitle', 'off', ...
        'Color', [1 0.9 0.9], 'Position', [500 500 600 400]);
    axes('Visible', 'off');
    
    % Main error title
    uicontrol('Style', 'text', 'Position', [50 300 500 60], ...
        'String', 'TUMOR DETECTION FAILED', ...
        'FontSize', 16, 'FontWeight', 'bold', ...
        'ForegroundColor', 'red', 'BackgroundColor', [1 0.9 0.9]);
    
    % Error message
    uicontrol('Style', 'text', 'Position', [50 200 500 80], ...
        'String', ['Error: ' err_msg], ...
        'FontSize', 12, 'HorizontalAlignment', 'left', ...
        'ForegroundColor', 'black', 'BackgroundColor', [1 0.9 0.9]);
    
    % Troubleshooting header
    uicontrol('Style', 'text', 'Position', [50 120 500 20], ...
        'String', 'Troubleshooting Steps:', ...
        'FontSize', 12, 'FontWeight', 'bold', ...
        'ForegroundColor', 'blue', 'BackgroundColor', [1 0.9 0.9]);
    
    % Troubleshooting list
    uicontrol('Style', 'text', 'Position', [70 40 460 80], ...
        'String', { ...
        '1. Verify Python and package paths', ...
        '2. Check model/image file existence', ...
        '3. Ensure OpenCV installed (pip install opencv-python)', ...
        '4. Test with simpler image'}, ...
        'FontSize', 10, 'HorizontalAlignment', 'left', ...
        'ForegroundColor', 'black', 'BackgroundColor', [1 0.9 0.9]);
end