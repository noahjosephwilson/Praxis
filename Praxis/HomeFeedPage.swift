// HomeFeedPage.swift
import SwiftUI

struct HomeFeedPage: View {
    @EnvironmentObject var auth: AuthViewModel
    @State private var activeFriends: Int = 6

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Your study feed will appear here.")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)                 // inline = fixed height
        .toolbarBackground(Color.white, for: .navigationBar)    // opaque background
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar(.visible, for: .navigationBar)
        .tint(.black)
        .modifier(FixedInlineNavBar())                          // <-- key: unify appearances
        .toolbar {
            // LEFT: Friends (28pt, like before)
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    // TODO: show friends list later
                } label: {
                    FriendsIconWithBadge(count: activeFriends, size: 28)
                }
                .accessibilityLabel("Friends")
            }

            // RIGHT: Profile monogram (non-interactive), 32pt to match You page
            ToolbarItem(placement: .navigationBarTrailing) {
                FeedAvatarMonogram(email: auth.user?.email, size: 32)
                    .allowsHitTesting(false)
            }
        }
    }
}

// Make standard & scroll-edge appearances identical to stop the "bounce"
private struct FixedInlineNavBar: ViewModifier {
    func body(content: Content) -> some View {
        content.onAppear {
            let nav = UINavigationBarAppearance()
            nav.configureWithOpaqueBackground()
            nav.backgroundColor = .white
            nav.shadowColor = nil
            nav.titleTextAttributes = [.foregroundColor: UIColor.black]
            UINavigationBar.appearance().standardAppearance = nav
            UINavigationBar.appearance().scrollEdgeAppearance = nav
            UINavigationBar.appearance().compactAppearance = nav
        }
    }
}

// MARK: - Components

private struct FriendsIconWithBadge: View {
    let count: Int
    var size: CGFloat = 28

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: "person.2")
                .font(.system(size: size * 0.75))
                .foregroundStyle(.black)
                .frame(width: size, height: size)

            if count > 0 {
                Text("\(min(count, 99))")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 5)
                    .frame(height: 18)
                    .background(Capsule().fill(Color.red))
                    .offset(x: 8, y: -8)
            }
        }
        .contentShape(Rectangle())
    }
}

private struct FeedAvatarMonogram: View {
    let email: String?
    var size: CGFloat = 32

    var body: some View {
        Text(Self.initial(from: email))
            .font(.headline.weight(.bold))                 // same text size as You page
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(Self.color(for: email)))
            .accessibilityLabel("Profile")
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

