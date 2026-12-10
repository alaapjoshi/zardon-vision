//
//  HomeView.swift
//  Zardon Vision
//
//  Created by Alaap Joshi on 5/13/23.
//

import AVFoundation
import SwiftUI

struct HomeView: View {
  @ObservedObject var voiceCommands: VoiceCommands
  let openTab: (VisionTab) -> Void
  @State private var showsQuickApps = false
  private let synthesizer = AVSpeechSynthesizer()

  private var microphoneLabel: String {
    voiceCommands.isEnabled ? "Stop listening" : "Start listening"
  }

  var body: some View {
    NavigationView {
      VStack {
        profileHeader
        VStack {
          ScrollView {
            Text("Help Like You've Never Experienced Before")
              .font(.title.bold())
              .multilineTextAlignment(.center)
              .padding()
              .frame(maxWidth: .infinity)

            Button {
              voiceCommands.toggle(open: openTab)
            } label: {
              Label(
                microphoneLabel,
                systemImage: voiceCommands.isEnabled ? "mic.slash.fill" : "mic.fill"
              )
              .font(.title2.bold())
              .multilineTextAlignment(.center)
              .padding()
              .frame(maxWidth: .infinity, minHeight: 64)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.accent)
            .accessibilityLabel(Text(microphoneLabel))
            .padding(.horizontal)
            .padding(.bottom, AppTheme.spacing)

            actionRow {
              Button(action: announcePanic) {
                HomeActionLabel(title: "PANIC", color: AppTheme.danger)
              }
            }
            Spacer(minLength: 20).frame(height: 20)
            actionRow {
              NavigationLink(destination: TextView()) {
                HomeActionLabel(title: "Text Recognition")
              }
            }
            Spacer(minLength: 20).frame(height: 20)
            actionRow {
              NavigationLink(destination: DescribeView()) {
                HomeActionLabel(title: "Object Recognition")
              }
            }
            Spacer(minLength: 14).frame(height: 14)
            actionRow {
              NavigationLink(destination: FacetimeView()) {
                HomeActionLabel(title: "Human Help Center")
              }
            }
            Spacer(minLength: 20).frame(height: 20)
            VStack {
              Button {
                showsQuickApps.toggle()
                speak("QUICK APPS")
              } label: {
                HomeActionLabel(title: "QUICK APPS", inset: 50)
              }

              if showsQuickApps {
                QuickAppsView(speak: speak)
              }
            }
            .navigationBarTitle("Zardon Vision")
            .font(.title)
            .multilineTextAlignment(.center)
            .padding()
            .frame(maxWidth: .infinity)
          }
        }
      }
      HStack {
        Spacer()
      }
    }
    .onAppear {
      if !voiceCommands.isEnabled { speak("Welcome to Zardon Vision, ") }
    }
  }

  private var profileHeader: some View {
    HStack {
      Image(systemName: "person.crop.circle.fill")
        .resizable()
        .frame(width: 50, height: 50)
        .clipShape(Circle())
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding([.top, .leading], 20)

        .overlay(
          Text("Morning!")
            .position(x: 120, y: 27)
            .foregroundStyle(.secondary)
        )
        .overlay(
          Text("Daniel Brown")
            .position(x: 140, y: 55)
            .foregroundStyle(.primary)
            .font(.system(size: 20))
        )

        .overlay(
          Image(systemName: "bell")
            .font(.system(size: 30.0))
            .position(x: 330, y: 42)
            .foregroundStyle(.secondary)

        )
    }

  }

  private func actionRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
    ZStack {
      content()
      Rectangle()
        .opacity(0.01)
        .frame(maxWidth: .infinity, maxHeight: AppTheme.actionHeight)
        .padding(EdgeInsets(top: 0, leading: 20, bottom: 30, trailing: 20))
    }
  }

  private func announcePanic() {
    speak("CLICK AGAIN TO CANCEL")
    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
      speak("ALERTING FAMILY MEMBERS AND CALLING HOSPITAL")
    }
  }

  private func speak(_ message: String) {
    synthesizer.speak(AVSpeechUtterance(string: message))
  }
}

private struct HomeActionLabel: View {
  let title: String
  var color = AppTheme.accent
  var inset: CGFloat = 20

  var body: some View {
    Text(title)
      .font(.title2.weight(.semibold))
      .padding(inset)
      .frame(maxWidth: .infinity, maxHeight: AppTheme.actionHeight)
      .background(color)
      .foregroundStyle(.white)
      .cornerRadius(AppTheme.radius)
      .contentShape(Rectangle())
  }
}

struct HomeView_Previews: PreviewProvider {
  static var previews: some View {
    HomeView(voiceCommands: VoiceCommands(), openTab: { _ in })
  }
}
