//
//  FacetimeView.swift
//  Zardon Vision
//
//  Created by Alaap Joshi on 5/13/23.
//

import AVFoundation
import SwiftUI

struct Contact: Identifiable {
  var id = UUID()
  var name: String
  var image: String
  var phoneNumber: String
  var availability: String
  var timezone: String
  var bio: String
  var hobbies: String
  var socialMediaHandle: String
}

let contacts = [
  Contact(
    name: "John Doe", image: "person.crop.circle.fill", phoneNumber: "5555550100",
    availability: "yes", timezone: "Eastern", bio: "I like Baseball and long walks on the beach",
    hobbies: "Mechanical Keyboards and cooking", socialMediaHandle: "@JohnDoe"),
  Contact(
    name: "Jane Smith", image: "person.crop.circle.fill", phoneNumber: "5555550100",
    availability: "no", timezone: "Eastern", bio: "I like Baseball and long walks on the beach",
    hobbies: "Mechanical Keyboards and cooking", socialMediaHandle: "@JaneSmith"),
  Contact(
    name: "Bob Johnson", image: "person.crop.circle.fill", phoneNumber: "5555550100",
    availability: "yes", timezone: "Western", bio: "I like to play Valorant and make websites!",
    hobbies: "Web development and PC Building", socialMediaHandle: "@BobJohnson"),
  Contact(
    name: "Mark Davis", image: "person.crop.circle.fill", phoneNumber: "5555550100",
    availability: "yes", timezone: "Pacific",
    bio: "I'm a dog lover and enjoy hiking in my free time.", hobbies: "Photography and reading",
    socialMediaHandle: "@EmilyDavis"),
  Contact(
    name: "Mike Chen", image: "person.crop.circle.fill", phoneNumber: "5555550100",
    availability: "no", timezone: "Eastern",
    bio: "I'm a foodie and love exploring new restaurants in the city.",
    hobbies: "Playing guitar and traveling", socialMediaHandle: "@MikeChen"),
  Contact(
    name: "Samantha Lee", image: "person.crop.circle.fill", phoneNumber: "5555550100",
    availability: "yes", timezone: "Central",
    bio: "I'm a coffee addict and enjoy trying different roasts.", hobbies: "Yoga and painting",
    socialMediaHandle: "@SamanthaLee"),
]

struct FacetimeView: View {
  let synthesizer = AVSpeechSynthesizer()
  let speechUtterance = AVSpeechUtterance(string: "Human Help Center")

  var body: some View {
    NavigationView {
      List(contacts) { contact in
        NavigationLink(destination: ContactDetailView(contact: contact)) {
          ContactRowView(contact: contact)

        }
      }
      .navigationTitle("Human Help Center")

    }
    .onAppear {
      synthesizer.speak(speechUtterance)
    }
  }
}

struct ContactRowView: View {

  var contact: Contact

  var body: some View {
    VStack {
      HStack {
        Image(systemName: contact.image)
          .resizable()
          .frame(width: 50, height: 50)
          .clipShape(Circle())
        Text(contact.name)
        Spacer()
        if contact.availability == "yes" {
          Button(action: {
            facetime(phoneNumber: contact.phoneNumber)
          }) {
            Image(systemName: "video.fill")
              .foregroundStyle(AppTheme.accent)
          }
        } else {
          Text("Not available")
            .foregroundStyle(.secondary)
        }
      }
    }

  }

}

struct ContactDetailView: View {
  var contact: Contact
  var body: some View {
    ScrollView {
      Image(systemName: contact.image)
        .resizable()
        .frame(width: 150, height: 150)
        .clipShape(Circle())
      Text(contact.name)
        .font(.largeTitle)
        .padding(10)
        .font(.title)
        .multilineTextAlignment(.center)
        .foregroundStyle(.primary)

      Text(contact.phoneNumber)
        .font(.title2)
        .padding(10)
        .foregroundStyle(.primary)

      if contact.availability == "yes" {
        Text("Available")
          .foregroundStyle(AppTheme.accent)
          .font(.title)
      } else {
        Text("Not Available")
          .foregroundStyle(.secondary)
          .font(.title)
          .foregroundStyle(.primary)

      }

      Text("Timezone: \(contact.timezone)")
        .font(.title2)
        .padding(10)
        .foregroundStyle(.primary)

      Text("Bio: \(contact.bio)")
        .font(.title2)
        .padding(10)
        .foregroundStyle(.primary)

      Text("Hobbies: \(contact.hobbies)")
        .font(.title2)
        .padding(10)
        .foregroundStyle(.primary)

      Text("Social Media Handles: \(contact.socialMediaHandle)")
        .font(.title2)
        .padding(10)
        .foregroundStyle(AppTheme.accent)

      Button(action: {
        facetime(phoneNumber: contact.phoneNumber)
      }) {
        Text("Call")
          .foregroundColor(.white)
          .font(.title2)
          .padding(.horizontal)
          .padding(.vertical, 10)
          .background(AppTheme.accent)
          .cornerRadius(AppTheme.radius)
      }
      .padding(.bottom, 20)
    }
    .background(AppTheme.background)
    .navigationBarTitle("", displayMode: .inline)

  }
}

struct FacetimeView_Previews: PreviewProvider {
  static var previews: some View {
    FacetimeView()
  }
}
private func facetime(phoneNumber: String) {
  if let facetimeURL: NSURL = NSURL(string: "facetime://\(phoneNumber)") {
    let application: UIApplication = UIApplication.shared
    if application.canOpenURL(facetimeURL as URL) {
      application.open(facetimeURL as URL)
    }
  }
}
