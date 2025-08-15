import SwiftUI

struct LandingView: View {
    var body: some View {
        ZStack {
            Brand.primary.ignoresSafeArea()

            VStack {
                VStack(spacing: 16) {
                    Text("Praxis")
                        .font(.system(size: 44, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Track your study sessions, connect with friends, and reach your goals.")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.95))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                }
                .padding(.top, 80)

                Spacer()

                VStack(spacing: 14) {
                    NavigationLink { SignupView() } label: {
                        Text("Sign Up")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .foregroundStyle(Brand.primary)
                            .background(.white, in: RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
                    }
                    NavigationLink { LoginView() } label: {
                        Text("Log In")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .foregroundStyle(.white)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.9), lineWidth: 1.5))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .tint(.white)
    }
}

