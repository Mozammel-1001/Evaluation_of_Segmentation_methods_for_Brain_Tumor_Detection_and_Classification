function run_python_script()
    % 1. Define paths
    pythonExe = "C:\Users\mhfra\AppData\Local\Programs\Python\Python311\python.exe";  % Use 'python3' on Linux/Mac if needed
    scriptPath = "yolo.py";  % Full path to your Python file
    % arg1 = 'input_value1';           % First argument to pass
    % arg2 = 'input_value2';           % Second argument to pass
    
    % 2. Build command
    command = sprintf('%s "%s"', pythonExe, scriptPath);
    
    % 3. Execute Python script
    [status, result] = system(command);
    
    % 4. Handle results
    if status == 0
        disp('Python script executed successfully!');
        disp('Output:');
        disp(result);
    else
        error('Python script failed: %s', result);
    end
end