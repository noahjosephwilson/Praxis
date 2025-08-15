import SwiftUI

struct SettingsPage: View {
    @EnvironmentObject var auth: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Section("Account") {
                HStack(spacing: 12) {
                    // Small monogram for context
                    Circle()
                        .fill(monogramColor(for: auth.user?.email))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Text(initial(from: auth.user?.email))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                        )

                    Text(auth.user?.email ?? "(no email)")
                        .font(.body)
                }
            }

            Section {
                Button(role: .destructive) {
                    auth.signOut()     // Auth gate returns to Landing
                } label: {
                    Text("Sign Out")
                        .font(.body.weight(.semibold))
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)

        // Hide default back and provide our own
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.visible, for: .navigationBar)
        .tint(.black)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.headline.weight(.semibold))
                        Text("You")
                            .font(.headline)
                    }
                    .foregroundColor(.black) // ensure black back button
                    .accessibilityLabel("Back to You")
                }
            }
        }
    }

    // MARK: - Helpers for inline monogram
    private func initial(from email: String?) -> String {
        let s = (email ?? "")
        let local = s.split(separator: "@").first.map(String.init) ?? s
        if let ch = local.first(where: { $0.isLetter }) {
            return String(ch).uppercased()
        }
        return "?"
    }

    private func monogramColor(for email: String?) -> Color {
        let palette: [Color] = [
            Color(red: 0.00, green: 0.63, blue: 0.60),
            Color(red: 0.96, green: 0.50, blue: 0.19),
            Color(red: 0.60, green: 0.47, blue: 0.86),
            Color(red: 0.22, green: 0.55, blue: 0.97),
            Color(red: 0.93, green: 0.33, blue: 0.31),
            Color(red: 0.18, green: 0.80, blue: 0.44),
            Color(red: 0.99, green: 0.76, blue: 0.18),
            Color(red: 0.15, green: 0.66, blue: 0.86),
        ]
        let s = email?.lowercased() ?? ""
        let idx = abs(s.hashValue) % palette.count
        return palette[idx]
    }
}

