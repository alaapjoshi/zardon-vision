//
//  CameraView.swift
//  Zardon Vision
//
//  Created by Alaap Joshi on 5/13/23.
//

import AVFoundation
import SwiftUI
import UIKit

struct CameraView: UIViewControllerRepresentable {

  @Binding var capturedImage: UIImage?
  @Environment(\.presentationMode) var presentationMode

  func makeUIViewController(context: Context) -> UIImagePickerController {
    let imagePicker = UIImagePickerController()
    imagePicker.sourceType = .camera
    imagePicker.delegate = context.coordinator
    return imagePicker
  }

  func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

  func makeCoordinator() -> Coordinator {
    Coordinator(self)
  }

  class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    let parent: CameraView

    init(_ parent: CameraView) {
      self.parent = parent
    }

    func imagePickerController(
      _ picker: UIImagePickerController,
      didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
      guard let image = info[.originalImage] as? UIImage else { return }
      parent.capturedImage = image
      parent.presentationMode.wrappedValue.dismiss()
      requestCaption(for: image)
    }

    private func requestCaption(for image: UIImage) {
      guard let imageData = image.jpegData(compressionQuality: 1) else { return }

      let url = URL(string: "http://192.168.0.111:20100/saveimage")!
      let boundary = UUID().uuidString
      var request = URLRequest(url: url)
      request.httpMethod = "POST"
      request.setValue(
        "multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

      let header =
        "--\(boundary)\r\n"
        + "Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n"
        + "Content-Type: image/jpeg\r\n\r\n"
      var body = Data(header.utf8)
      body.append(imageData)
      body.append(contentsOf: "\r\n--\(boundary)--\r\n".utf8)
      request.httpBody = body

      URLSession.shared.dataTask(with: request) { data, _, _ in
        guard let data, let caption = String(data: data, encoding: .utf8) else { return }
        let synthesizer = AVSpeechSynthesizer()
        let utterance = AVSpeechUtterance(string: caption)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        synthesizer.speak(utterance)
      }.resume()
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
      parent.presentationMode.wrappedValue.dismiss()
    }
  }
}
