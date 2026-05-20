import SwiftUI

struct SettingsView: View {
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    @State private var showContact = false

    var body: some View {
        List {
            aboutSection
            supportSection
            debugSection
        }
        .navigationTitle("Settings")
    }

    private var aboutSection: some View {
        Section {
            HStack {
                Text("VolAlarm")
                    .font(.headline)
                Spacer()
                Text("v1.0")
                    .foregroundStyle(.secondary)
            }

            LabeledContent("Made by", value: "zzoutuo")
        } header: {
            Text("About")
        }
    }

    private var supportSection: some View {
        Section {
            NavigationLink {
                ContactSupportView()
            } label: {
                Label("Contact Support", systemImage: "envelope.fill")
            }

            Link(destination: URL(string: "https://asunnyboy861.github.io/VolAlarm/support.html")!) {
                Label("Support Page", systemImage: "questionmark.circle.fill")
            }

            Link(destination: URL(string: "https://asunnyboy861.github.io/VolAlarm/privacy.html")!) {
                Label("Privacy Policy", systemImage: "hand.raised.fill")
            }
        } header: {
            Text("Support")
        }
    }

    private var debugSection: some View {
        Section {
            Button("Reset Onboarding", role: .destructive) {
                hasLaunchedBefore = false
            }
        } header: {
            Text("Debug")
        } footer: {
            Text("VolAlarm \u{2014} Your alarm volume, independent at last.")
        }
    }
}
