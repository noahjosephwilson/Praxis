import SwiftUI

struct MapsPage: View {
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            VStack(spacing: 12) {
                Text("Maps")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .padding(.top, 8)
                Text("Find study spots and nearby friends (coming soon).")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

