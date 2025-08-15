// LoginView.swift
import SwiftUI

private let fieldHeight: CGFloat = 48

struct LoginView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var busy = false
    @FocusState private var focused: Field?
    enum Field { case email, password }

    private let stackSpacing: CGFloat = 16

    var formValid: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !password.isEmpty
    }

    var body: some View {
        ZStack {
            Brand.primary.ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Log In")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 8)

                VStack(spacing: stackSpacing) {
                    // Email
                    LabeledField(title: "Email") {
                        TextField("", text: $email)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .submitLabel(.next)
                            .focused($focused, equals: .email)
                            .onSubmit { focused = .password }
                    }

                    // Password
                    LabeledField(title: "Password") {
                        HStack(spacing: 0) {
                            if showPassword {
                                TextField("", text: $password).textContentType(.password)
                            } else {
                                SecureField("", text: $password).textContentType(.password)
                            }
                            Button { showPassword.toggle() } label: {
                                Text(showPassword ? "Hide" : "Show")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 12).padding(.vertical, 10)
                                    .foregroundStyle(.white)
                            }
                        }
                        .focused($focused, equals: .password)
                        .submitLabel(.go)
                        .onSubmit { Task { await emailLogin() } }
                    }

                    // tiny "or"
                    Text("or")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.95))
                        .padding(.top, 6)

                    // Google button (same height as fields)
                    Button { Task { await googleAuth() } } label: {
                        HStack(spacing: 10) {
                            ZStack {
                                Circle().fill(.white).frame(width: 22, height: 22)
                                Text("G").font(.system(size: 14, weight: .black, design: .rounded))
                                    .foregroundStyle(ProviderColor.google)
                            }
                            Text("Continue with Google")
                                .font(.headline.weight(.semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(1.0)
                                .fixedSize(horizontal: true, vertical: false)
                                .dynamicTypeSize(.medium)
                        }
                        .frame(maxWidth: .infinity, minHeight: fieldHeight, maxHeight: fieldHeight)
                        .foregroundStyle(.white)
                        .background(RoundedRectangle(cornerRadius: 14).fill(ProviderColor.google))
                        .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
                    }
                    .disabled(busy)
                }
                .padding(.horizontal, 22)

                // Primary email login
                Button { Task { await emailLogin() } } label: {
                    Text("Log In")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: fieldHeight, maxHeight: fieldHeight)
                        .foregroundStyle(Brand.primary)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
                }
                .padding(.horizontal, 22)
                .opacity(formValid && !busy ? 1 : 0.5)
                .disabled(!formValid || busy)

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
            .onTapGesture { hideKeyboard() }
            .gesture(DragGesture().onChanged { _ in hideKeyboard() })

            if busy { ProgressView().tint(.white) }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .tint(.white)
        .onAppear { focused = .email }
    }

    private func emailLogin() async {
        guard formValid else { return }
        busy = true
        defer { busy = false }
        do {
            _ = try await AuthManager.shared.signIn(email: email, password: password)
            await MainActor.run { dismiss() }   // pop Login immediately
            // RootSwitcherView will show Home because user != nil
        } catch {
            print("Email login error:", error)
        }
    }

    private func googleAuth() async {
        busy = true
        defer { busy = false }
        do {
            _ = try await AuthManager.shared.signInWithGoogle()
            await MainActor.run { dismiss() }   // pop Login immediately
        } catch {
            print("Google auth error:", error)
        }
    }
}

// Shared field style + label
private struct LabeledField<Content: View>: View {
    let title: String
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.9))
            content()
                .modifier(FieldStyle())
        }
    }
}

private struct FieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 14)
            .frame(minHeight: fieldHeight, maxHeight: fieldHeight)
            .foregroundStyle(.white)
            .background(.white.opacity(0.12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.28), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// Dismiss keyboard helper (put once in your project; remove duplicates)
#if canImport(UIKit)
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
#endif

#Preview { NavigationStack { LoginView() } }

