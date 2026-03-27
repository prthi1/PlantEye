from fastapi import FastAPI, File, UploadFile
import tensorflow as tf
import numpy as np
from PIL import Image
import io

app = FastAPI()



# Load SavedModel as inference layer
model = tf.keras.layers.TFSMLayer(
    "saved_model",
    call_endpoint="serving_default"
)
# ✅ Labels (MUST match training order)
labels = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Leaf_Mold",
    "Tomato___Septoria_leaf_spot",
    "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato___Target_Spot",
    "Tomato___Tomato_mosaic_virus",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___healthy"
]

# 🔥 Preprocess
def preprocess_image(image: Image.Image):
    image = image.resize((224, 224))
    img_array = np.array(image)

    img_array = (img_array / 127.5) - 1  # MobileNetV3

    img_array = np.expand_dims(img_array, axis=0)
    return img_array


@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    contents = await file.read()

    image = Image.open(io.BytesIO(contents)).convert("RGB")

    input_data = preprocess_image(image)

    outputs = model(input_data)

# Extract tensor from dict
    predictions = list(outputs.values())[0].numpy()

    predicted_index = int(np.argmax(predictions[0]))
    confidence = float(np.max(predictions[0]) * 100)

    return {
        "class": labels[predicted_index],
        "confidence": round(confidence, 2)
    }