import SwiftUI

struct ContactSupportView: View {
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var selectedSubject = "General"
    @State private var customSubject = ""
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var showError = false
    @State private var errorMessage = ""

    private let subjects = [
        "General",
        "Feature Suggestion",
        "Bug Report",
        "Usage Question",
        "Performance Issue",
        "UI Improvement",
        "Other"
    ]

    private let backendURL = "https://feedback-board.iocompile67692.workers.dev"

    var body: some View {
        Form {
            Section {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ], spacing: 8) {
                    ForEach(subjects, id: \.self) { subject in
                        Button {
                            selectedSubject = subject
                        } label: {
                            Text(subject)
                                .font(.caption.bold())
                                .foregroundStyle(selectedSubject == subject ? .white : .primary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(selectedSubject == subject ? Color.orange : Color(.systemGray6))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }

                if selectedSubject == "Other" {
                    TextField("Custom subject", text: $customSubject)
                }
            } header: {
                Text("Subject")
            }

            Section {
                TextField("Name", text: $name)
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
            }

            Section {
                TextEditor(text: $message)
                    .frame(minHeight: 120)
            } header: {
                Text("Message")
            }

            Section {
                Button {
                    submitFeedback()
                } label: {
                    HStack {
                        Spacer()
                        if isSubmitting {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Submit")
                                .font(.headline)
                        }
                        Spacer()
                    }
                }
                .disabled(isSubmitting || name.isEmpty || email.isEmpty || message.isEmpty)
                .listRowBackground(Color.orange)
                .tint(.white)
            }
        }
        .navigationTitle("Contact Support")
        .alert("Thank You!", isPresented: $showSuccess) {
            Button("OK") { }
        } message: {
            Text("Your feedback has been submitted successfully.")
        }
        .alert("Submission Failed", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }

    private func submitFeedback() {
        isSubmitting = true

        let subject = selectedSubject == "Other" ? customSubject : selectedSubject

        let body: [String: String] = [
            "name": name,
            "email": email,
            "subject": subject,
            "message": message,
            "app_name": "VolAlarm"
        ]

        guard let url = URL(string: "\(backendURL)/api/feedback") else {
            isSubmitting = false
            errorMessage = "Invalid server URL"
            showError = true
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            isSubmitting = false
            errorMessage = "Failed to encode data"
            showError = true
            return
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            Task { @MainActor in
                isSubmitting = false

                if let error {
                    errorMessage = error.localizedDescription
                    showError = true
                    return
                }

                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    showSuccess = true
                    name = ""
                    email = ""
                    message = ""
                    customSubject = ""
                    selectedSubject = "General"
                } else {
                    errorMessage = "Server error. Please try again."
                    showError = true
                }
            }
        }.resume()
    }
}
