import SwiftUI

struct RecordPage: View {
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Record")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .padding(.top, 8)

                Text("Start a focused study session.")
                    .foregroundStyle(.secondary)

                Button {
                    // TODO: start session
                } label: {
                    Text("Start Session")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundStyle(.white)
                        .background(Color.orange, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                }
                .padding(.horizontal, 24)

                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

