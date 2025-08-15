import SwiftUI

struct GroupsPage: View {
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            VStack(spacing: 12) {
                Text("Groups")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .padding(.top, 8)
                Text("Create or join study groups (coming soon).")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

