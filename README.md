<p align="center"><img src="docs/images/banner.png" alt="Zardon Vision, second place overall at MontyHacks VI"></p>

Zardon Vision is an iOS app that reads printed text and describes photos aloud for people with low vision.

![Swift](https://img.shields.io/badge/Swift-5-FA7343?style=flat&logo=swift&logoColor=white) ![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2015%2B-0D96F6?style=flat&logo=swift&logoColor=white) ![Python](https://img.shields.io/badge/Python-Flask-3776AB?style=flat&logo=python&logoColor=white) ![License](https://img.shields.io/badge/license-MIT-blue?style=flat)

## Highlights

- **2nd overall** at MontyHacks VI.
- **1,319 lines of Swift** implement the iOS app, including on-device document scanning and text-to-speech.
- **6 voice actions** open Home, OCR, Object Rec, Depth, or Faces, or stop listening.
- **Spoken photo captions** use a ViT-GPT2 model served by Flask.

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

## How it works

~~~mermaid
flowchart LR
  Scan[VisionKit document camera] --> OCR[Apple Vision text recognition]
  OCR --> Speech[AVSpeechSynthesizer]
  Photo[Photo capture] -->|POST /saveimage| Flask[Flask server]
  Flask --> Model[ViT-GPT2 image captioning]
  Model -->|Caption returned to app| Speech
  Mic[Apple Speech] --> Tabs[SwiftUI tab selection]
~~~

VisionKit scans pages, Apple Vision recognizes the text on the phone, and AVFoundation reads the selected page aloud. For photo descriptions, the app uploads a JPEG to Flask and speaks the caption returned by ViT-GPT2. Apple Speech recognizes English commands, and the app confirms navigation with VoiceOver or speech synthesis.

## Run it

Use a Mac with Xcode, a physical iPhone running iOS 15 or later, and Python 3 with `venv` and `pip`. Connect the iPhone and server to the same local network. The server downloads the captioning model on first launch.

From the repository root, install the dependencies and start the server.

```bash
python3 -m venv server/.venv
source server/.venv/bin/activate
python -m pip install -r server/requirements.txt
python server/server.py
```

Open `ios/Zardon Vision.xcodeproj` in Xcode. Set the host in [CameraView.swift](ios/Zardon%20Vision/Describe/CameraView.swift) to the server computer’s local IP address and keep port `20100` and path `/saveimage`. Select your signing team and connected iPhone, then press **Run**.

- **OCR:** Tap **Scan**, capture a page, then open the recognized text to hear it.
- **Object Rec:** Tap **Take Photo** and allow camera access. The app reads the caption when the server responds.
- **Home:** Tap **Start listening**, grant microphone and speech recognition permissions, and try “Read text,” “Describe,” or “Home.”

Open [website/index.html](website/index.html) to view the static project site.

## Stack

| Layer | Technology |
|---|---|
| iOS | Swift 5, SwiftUI, VisionKit, Apple Vision |
| Speech | Apple Speech, VoiceOver, AVFoundation |
| Captioning | Python, Flask, Pillow, PyTorch, Hugging Face Transformers (ViT-GPT2) |
| Website | HTML, CSS |

## Notes

- Photo captioning requires the Flask server. The app uses a hard-coded HTTP endpoint. If App Transport Security blocks the request, configure an HTTPS endpoint.
- The server stores uploads at a shared path, so simultaneous requests can overwrite each other’s photos.
- The Human Help Center uses sample contacts and preset availability. Call controls attempt to open FaceTime with a sample number.
- Depth attempts to launch TrueDepth Streamer. Faces is a placeholder.

## Author

Alaap Joshi · [GitHub](https://github.com/alaapjoshi) · [LinkedIn](https://linkedin.com/in/alaapjoshi)

## License

[MIT](LICENSE)
