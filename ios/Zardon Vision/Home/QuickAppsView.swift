import SwiftUI

struct QuickAppsView: View {
  let speak: (String) -> Void

  var body: some View {
    VStack {
      HStack {
        shortcut("Uber", url: "uber://", announcement: "Opening Uber")
        shortcut("Dominoes", url: "Domino's Pizza USA://", announcement: "Opening Dominoes")
          .padding()
      }
      HStack {
        shortcut("Uber Eats", url: "Uber Eats: Food Delivery://", announcement: "Uber Eats")
        customizeButton
          .padding()
      }
      HStack {
        customizeButton
      }
    }
  }

  private var customizeButton: some View {
    shortcut("Customize \(Image(systemName: "star"))", url: "Google://")
  }

  private func shortcut(
    _ title: LocalizedStringKey, url: String, announcement: String? = nil
  ) -> some View {
    Button(title) {
      if let announcement { speak(announcement) }
      if let destination = URL(string: url) {
        UIApplication.shared.open(destination)
      }
    }
    .font(.headline)
    .padding()
    .background(AppTheme.accent.opacity(0.12))
    .foregroundStyle(.primary)
    .cornerRadius(AppTheme.radius)
  }
}
