import SwiftUI

struct ProfilePage: View {
    @EnvironmentObject var auth: AuthViewModel

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            VStack(spacing: 20) {
                Text(auth.user?.email ?? "(no email)")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 24)
                    .multilineTextAlignment(.center)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
        }
        .navigationTitle("You")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar(.visible, for: .navigationBar)   // <-- make sure it shows here
        .tint(.black)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                NavigationLink(destination: SettingsPage()) {
                    Image(systemName: "gearshape")
                        .imageScale(.large)
                        .foregroundColor(.gray)
                        .accessibilityLabel("Settings")
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                ProfileMonogram(email: auth.user?.email)
            }
        }
    }
}

private struct ProfileMonogram: View {
    let email: String?
    var body: some View {
        Text(Self.initial(from: email))
            .font(.headline.weight(.bold))
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(Circle().fill(Self.color(for: email)))
    }
    private static func initial(from email: String?) -> String {
        let s = (email ?? "")
        let local = s.split(separator: "@").first.map(String.init) ?? s
        if let ch = local.first(where: { $0.isLetter }) { return String(ch).uppercased() }
        return "?"
    }
    private static func color(for email: String?) -> Color {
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
        let idx = abs((email ?? "").lowercased().hashValue) % palette.count
        return palette[idx]
    }
}

