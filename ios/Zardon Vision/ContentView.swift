//
//  ContentView.swift
//  Zardon Vision
//
//  Created by Alaap Joshi on 5/13/23.
//

import SwiftUI
import AVFoundation

let viewPageActivityType = "com.app.facetime"

let viewPageActivity: NSUserActivity = {
    let userActivity = NSUserActivity(activityType: viewPageActivityType)
    userActivity.title = "View facetime"
    userActivity.isEligibleForSearch = true
    userActivity.isEligibleForPrediction = true
    return userActivity
}()

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        userActivity = viewPageActivity
    }
}
struct ContentView: View {
    @StateObject private var voiceCommands = VoiceCommands()
    @State private var selectedTab: VisionTab = .home
    @State private var homeNavigationID = UUID()
    @Environment(\.scenePhase) private var scenePhase

    private func open(_ tab: VisionTab) {
        if tab == .home { homeNavigationID = UUID() }
        selectedTab = tab
    }

    let synthesizer = AVSpeechSynthesizer()
    let message = ""

    func speak(_ message: String) {
           let utterance = AVSpeechUtterance(string: message)
           synthesizer.speak(utterance)
       }
    

    var body: some View {
        ZStack {
        TabView(selection: $selectedTab) {
            HomeView(voiceCommands: voiceCommands, openTab: open)
                .id(homeNavigationID)
                .tag(VisionTab.home)
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
            DescribeView()
                .tag(VisionTab.describe)
                .tabItem {
                    Image(systemName: "mappin.and.ellipse")
                    Text("Object Rec")
                }
            TextView()
                .tag(VisionTab.text)
                .tabItem {
                    Image(systemName: "text.magnifyingglass")
                    Text("OCR")
                }
            DepthView()
                .tag(VisionTab.depth)
                .tabItem {
                    Image(systemName: "figure.walk")
                    Text("Depth Perception")
                }
            FacetimeView()
                .tag(VisionTab.facetime)
                .tabItem {
                    Image(systemName: "video.fill")
                    Text("Facetime")
                }
            FacialReconView()
                .tag(VisionTab.faces)
                .tabItem {
                    Image(systemName: "person.fill.questionmark")
                    Text("Facial Rec")
                }


        }
        .accentColor(.red)
        .onChange(of: scenePhase) { phase in
            if phase == .background { voiceCommands.stop() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { notification in
            if notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue {
                voiceCommands.stop()
            }
        }
        }

    }
    struct ContentView_Previews: PreviewProvider {
        static var previews: some View {
            

            ContentView()
                .previewDevice(PreviewDevice(rawValue: "iPhone 11"))
                .previewDisplayName("iPhone 11")
        }
    }
}
