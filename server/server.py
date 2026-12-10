from pathlib import Path

import torch
from flask import Flask, request
from PIL import Image
from transformers import AutoTokenizer, VisionEncoderDecoderModel, ViTImageProcessor

MODEL_NAME = 'nlpconnect/vit-gpt2-image-captioning'
GENERATION_OPTIONS = {'max_length': 16, 'num_beams': 4}
IMAGE_PATH = Path(__file__).resolve().parent / 'images' / 'image.png'

model = VisionEncoderDecoderModel.from_pretrained(MODEL_NAME)
image_processor = ViTImageProcessor.from_pretrained(MODEL_NAME)
tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
model.to(device)

IMAGE_PATH.parent.mkdir(exist_ok=True)
app = Flask(__name__)


def predict_step(image_paths):
  images = []
  for image_path in image_paths:
    with Image.open(image_path) as image:
      images.append(image.convert('RGB'))

  pixel_values = image_processor(images=images, return_tensors='pt').pixel_values
  output_ids = model.generate(pixel_values.to(device), **GENERATION_OPTIONS)
  captions = tokenizer.batch_decode(output_ids, skip_special_tokens=True)
  return [caption.strip() for caption in captions]


@app.route('/saveimage', methods=['POST'])
def save_image():
  upload = request.files.get('file')
  if upload is None or upload.filename == '':
    return 'No file uploaded', 400

  upload.save(IMAGE_PATH)
  return predict_step([IMAGE_PATH])[0], 200


if __name__ == '__main__':
  app.run(host='0.0.0.0', port=20100)
