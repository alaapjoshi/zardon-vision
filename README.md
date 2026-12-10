# Zardon Vision

> An iOS app that reads printed text and describes photos aloud for people with low vision.

![Swift](https://img.shields.io/badge/Swift-5-FA7343?style=flat&logo=swift&logoColor=white) ![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2015%2B-0D96F6?style=flat&logo=swift&logoColor=white) ![Python](https://img.shields.io/badge/Python-Flask-3776AB?style=flat&logo=python&logoColor=white) ![License](https://img.shields.io/badge/license-MIT-blue?style=flat)

![Project cover](docs/images/cover.png)

## About

Zardon Vision helps people with low vision read a page or hear a description of what they photograph. The app uses large, high-contrast controls and spoken navigation. Text recognition runs on the phone, while photo captions come from a Python server. Built for MontyHacks VI, where it placed second overall.

## Features

- Scans printed pages with the document camera and reads recognized text aloud when you open a page.
- Takes a photo, sends it to the captioning server, and speaks the returned caption.
- Opens tools with English voice commands and confirms navigation through VoiceOver or text-to-speech.
- Shows sample helper profiles with preset availability and opens FaceTime from the call controls.

## Gallery

<table>
  <tr>
    <td width="50%"><img src="docs/images/gallery-1.png" alt="Zardon Vision home screen with large red buttons for Panic, Text Recognition, Object Recognition, and Human Help Center" /><br /><sub>Home screen with large, high-contrast buttons and a tab bar</sub></td>
    <td width="50%"><img src="docs/images/gallery-2.png" alt="Terminal running python server.py, then a curl upload of coast.jpg returning the caption a large body of water with mountains" /><br /><sub>Server started, then a photo uploaded with curl and a caption returned</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/gallery-3.png" alt="Three steps: Scan with the VisionKit document camera, Recognize with Apple Vision, Read aloud with an en-US voice" /><br /><sub>Scan, recognize, and read aloud, all on the phone</sub></td>
    <td width="50%"><img src="docs/images/gallery-4.png" alt="Human Help Center list of six sample helpers, two marked Not available, with video icons for the rest" /><br /><sub>Human Help Center listing sample helpers and their availability</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/gallery-5.png" alt="Profile for the sample helper Bob Johnson with availability, time zone, bio, hobbies, social handle, and a Call button" /><br /><sub>A sample helper profile with a Call button</sub></td>
    <td width="50%"><img src="docs/images/gallery-6.png" alt="Architecture diagram linking the iOS app to Apple Vision, the Flask server with ViT-GPT2, FaceTime, and AVSpeechSynthesizer" /><br /><sub>How the app, the captioning server, and speech fit together</sub></td>
  </tr>
</table>

## Tech Stack

| Layer | Technology |
|---|---|
| iOS app | Swift 5, SwiftUI, VisionKit document camera, Vision text recognition |
| Speech | Apple Speech, VoiceOver announcements, AVFoundation speech synthesis |
| Captioning server | Python, Flask, Pillow, PyTorch, Hugging Face Transformers (ViT-GPT2) |
| Website | HTML, CSS |
| Tools | Xcode |

## Getting Started

### Prerequisites

- A Mac with Xcode and a physical iPhone running iOS 15 or later for the camera features
- Python 3 with `venv` and `pip` for the captioning server
- A local network shared by the iPhone and the server, plus a connection to download the model on first launch

### Installation

~~~bash
git clone https://github.com/alaapjoshi/Zardon-Vision.git
cd Zardon-Vision
python3 -m venv server/.venv
source server/.venv/bin/activate
python -m pip install -r server/requirements.txt
~~~

### Usage

Start the captioning server from the repository root with the virtual environment active.

~~~bash
python server/server.py
~~~

Open `ios/Zardon Vision.xcodeproj` in Xcode. In [CameraView.swift](ios/Zardon%20Vision/Describe/CameraView.swift), set the URL host to the server computer's local IP address and keep port `20100` and path `/saveimage`. Select your signing team and connected iPhone, then press Run. The app's current endpoint uses HTTP. If App Transport Security blocks the request for your setup, configure the app to use an HTTPS endpoint.

- **Read a page.** Open **OCR**, tap **Scan**, capture a page, and open the recognized text to hear it.
- **Describe a photo.** Open **Object Rec**, tap **Take Photo**, and allow camera access. The app reads the caption when the server responds.
- **Navigate by voice.** On **Home**, tap **Start listening** and allow microphone and speech recognition access. Say “Read text,” “Describe,” or “Home.” “Depth” opens a tab that attempts to launch an external app, and “Faces” opens a placeholder. Say “Stop listening” to turn off voice navigation.

Open `website/index.html` in a browser to view the static project site.

## Project Structure

~~~text
Zardon-Vision/
  ios/Zardon Vision/       # SwiftUI app: Home, Text, Describe, Facetime, Depth, Facial Recognition, VoiceCommands.swift
  ios/Zardon Vision.xcodeproj
  server/server.py         # Flask upload endpoint and captioning model
  server/requirements.txt  # Python dependencies
  website/                 # Static project site
  docs/images/             # Cover and gallery images (sources in docs/images/src)
  LICENSE                  # MIT license
~~~

## How It Works

~~~mermaid
flowchart LR
  Scan[VisionKit document camera] --> OCR[Apple Vision text recognition]
  OCR --> Speech[AVSpeechSynthesizer]
  Photo[Photo capture] -->|POST /saveimage| Flask[Flask server]
  Flask --> Model[ViT-GPT2 image captioning]
  Model -->|Caption returned to app| Speech
  Mic[Apple Speech] --> Tabs[SwiftUI tab selection]
~~~

The text reader uses `VNRecognizeTextRequest` in accurate mode with language correction. The photo tool sends a JPEG as a multipart form upload. Flask saves the upload, runs the model with four beams and a maximum generation length of 16 tokens, then returns the caption as plain text. Voice navigation matches recognized phrases to tabs and resumes listening after the spoken confirmation.

## Future Improvements

- Make the captioning endpoint configurable and support HTTPS.
- Replace the single server-side upload path so simultaneous requests can process their own photos.
- Add depth measurement within the app.
- Implement the facial recognition screen.

## Author

**Alaap Joshi** - Computer Science + Data Science, Rutgers University-New Brunswick
[GitHub](https://github.com/alaapjoshi) | [LinkedIn](https://linkedin.com/in/alaapjoshi)

## License

MIT. See [LICENSE](LICENSE).
