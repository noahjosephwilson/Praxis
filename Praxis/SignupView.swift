// SignupView.swift
import SwiftUI

private let fieldHeight: CGFloat = 48

struct SignupView: View {
    @Environment(\.dismiss) private var dismiss

    enum Mode { case choice, email }
    @State private var mode: Mode = .choice

    // email flow
    @State private var email = ""
    @State private var password = ""
    @State private var confirm = ""
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var busy = false
    @FocusState private var focused: Field?
    enum Field { case email, password, confirm }

    private var passwordsMatch: Bool { !password.isEmpty && password == confirm }
    private var formValid: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && passwordsMatch
    }

    var body: some View {
        ZStack {
            Brand.primary.ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Sign Up")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 8)

                VStack(spacing: 16) {
                    if mode == .choice {
                        choiceView
                    } else {
                        emailFormView
                    }
                }
                .padding(.horizontal, 22)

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
    }

    // MARK: - Step 1: choice
    private var choiceView: some View {
        VStack(spacing: 16) {
            Button { Task { await googleAuth() } } label: {
                HStack(spacing: 10) {
                    ZStack {
                        Circle().fill(.white).frame(width: 22, height: 22)
                        Text("G").font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundStyle(ProviderColor.google)
                    }
                    Text("Sign up with Google")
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

            Text("or")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.95))
                .padding(.top, 6)

            Button { mode = .email; focused = .email } label: {
                Text("Sign up with Email")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: fieldHeight, maxHeight: fieldHeight)
                    .foregroundStyle(Brand.primary)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
            }
        }
    }

    // MARK: - Step 2: email-only form (email, password, confirm)
    private var emailFormView: some View {
        VStack(spacing: 16) {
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

            LabeledField(title: "Password") {
                HStack(spacing: 0) {
                    if showPassword {
                        TextField("", text: $password).textContentType(.newPassword)
                    } else {
                        SecureField("", text: $password).textContentType(.newPassword)
                    }
                    Button { showPassword.toggle() } label: {
                        Text(showPassword ? "Hide" : "Show")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12).padding(.vertical, 10)
                            .foregroundStyle(.white)
                    }
                }
                .focused($focused, equals: .password)
                .submitLabel(.next)
                .onSubmit { focused = .confirm }
            }

            LabeledField(title: "Confirm Password") {
                HStack(spacing: 0) {
                    if showConfirmPassword {
                        TextField("", text: $confirm).textContentType(.newPassword)
                    } else {
                        SecureField("", text: $confirm).textContentType(.newPassword)
                    }
                    Button { showConfirmPassword.toggle() } label: {
                        Text(showConfirmPassword ? "Hide" : "Show")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12).padding(.vertical, 10)
                            .foregroundStyle(.white)
                    }
                }
                .focused($focused, equals: .confirm)
                .submitLabel(.done)
            }

            Button { Task { await emailSignup() } } label: {
                Text("Create Account")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: fieldHeight, maxHeight: fieldHeight)
                    .foregroundStyle(Brand.primary)
                    .background(.white, in: RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
            }
            .opacity(formValid && !busy ? 1 : 0.5)
            .disabled(!formValid || busy)
        }
        .onAppear { if focused == nil { focused = .email } }
    }

    private func emailSignup() async {
        guard formValid else { return }
        busy = true
        defer { busy = false }
        do {
            _ = try await AuthManager.shared.signUp(email: email, password: password)
            await MainActor.run { dismiss() }   // pop Signup immediately
            // RootSwitcherView will flip to Home (user != nil)
        } catch {
            print("Email signup error:", error)
        }
    }

    private func googleAuth() async {
        busy = true
        defer { busy = false }
        do {
            _ = try await AuthManager.shared.signInWithGoogle()
            await MainActor.run { dismiss() }   // pop Signup immediately
        } catch {
            print("Google auth error:", error)
        }
    }
}

// MARK: - Shared label/field styling (matches Login)
private struct LabeledField<Content: View>: View {
    let title: String
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.9))
            content().modifier(FieldStyle())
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

#Preview { NavigationStack { SignupView() } }

