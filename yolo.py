import torch
from ultralytics import YOLO
from IPython.display import Image, display
import os

# Load your saved model
model = YOLO("my_tumor_model.pt")
save_dir = r"F:\A(N & R)\3-1\Project\EEE 312\Project\final"

# Predict with forced overwriting
path = r"F:\A(N & R)\3-1\Project\EEE 312\Project\final\tumor_image.jpg"
results = model.predict(
    source=path,
    conf=0.25,
    save=True,          # Enable saving
    project=save_dir,   # Set main output directory
    name="predict",     # Fixed subdirectory name
    exist_ok=True       # Allow overwriting existing files
)

# Get the output path
output_path = os.path.join(save_dir, "predict", os.path.basename(path))

# Display the saved image
display(Image(filename=output_path))