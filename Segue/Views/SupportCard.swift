import SwiftUI

/// Shown instead of a playlist when someone may be in danger.
struct SupportCard: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("That sounds really heavy, and you don't have to carry it alone.")
                .font(.headline)
            Text("In the US, you can call or text 988 at any hour to talk with someone. It's free. Outside the US, your local emergency number can help.")

            if let call = URL(string: "tel:988") {
                Link(destination: call) {
                    Label("Call 988", systemImage: "phone.fill")
                }
            }
            if let text = URL(string: "sms:988") {
                Link(destination: text) {
                    Label("Text 988", systemImage: "message.fill")
                }
            }

            Button("I'm safe, take me to the music", action: onContinue)
                .foregroundStyle(.secondary)
        }
        // Without this, tapping anywhere in the row would press every button.
        .buttonStyle(.borderless)
        .padding(.vertical, 8)
    }
}
