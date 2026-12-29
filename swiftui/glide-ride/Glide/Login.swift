import SwiftUI

struct LoginView: View {
    @EnvironmentObject var flow: Flow
    @State private var caret = true
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GlideLogo(draw: 1, size: 48).padding(.top, 24)
            Text(flow.showOTP ? "Enter the code" : "Welcome to Glide")
                .font(.system(size: 32, weight: .heavy, design: .rounded)).padding(.top, 26)
                .contentTransition(.opacity)
            Text(flow.showOTP ? "We sent a 6-digit code to \(flow.phone)" : "Sign in with your phone number. No passwords.")
                .font(.system(size: 16)).foregroundStyle(Theme.text2).padding(.top, 8)
            if !flow.showOTP {
                HStack(spacing: 12) {
                    Text("🇪🇨").font(.system(size: 24))
                    Text(flow.phone.isEmpty ? "Phone number" : flow.phone)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(flow.phone.isEmpty ? Theme.text2 : .white)
                    Rectangle().fill(Theme.mint).frame(width: 2, height: 24).opacity(caret ? 1 : 0)
                    Spacer()
                }
                .padding(.horizontal, 18).frame(height: 64).card(18)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.mint.opacity(0.7), lineWidth: 1.5))
                .padding(.top, 30)
                .transition(.move(edge: .leading).combined(with: .opacity))
            } else {
                HStack(spacing: 10) {
                    ForEach(0..<6, id: \.self) { i in
                        let d = flow.otp[i]
                        Text(d).font(.system(size: 28, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity).frame(height: 62)
                            .background(d.isEmpty ? Theme.surface : Theme.mint.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(flow.verified ? Theme.mint : (d.isEmpty ? Color.white.opacity(0.08) : Theme.mint.opacity(0.7)), lineWidth: 1.5))
                            .scaleEffect(d.isEmpty ? 0.92 : 1)
                            .offset(y: d.isEmpty ? 4 : 0)
                    }
                }
                .padding(.top, 30)
                .transition(.move(edge: .trailing).combined(with: .opacity))
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 22)).foregroundStyle(Theme.mint)
                        .symbolEffect(.bounce, value: flow.verified)
                    Text("Verified").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.mint)
                }
                .padding(.top, 18).opacity(flow.verified ? 1 : 0).scaleEffect(flow.verified ? 1 : 0.6, anchor: .leading)
            }
            Spacer()
            if !flow.showOTP {
                PrimaryButton(title: "Continue", trigger: flow.continueTap, icon: "arrow.right")
                    .opacity(flow.phone.count > 10 ? 1 : 0.45)
                    .animation(.easeOut, value: flow.phone.count > 10)
                    .padding(.bottom, 12)
            }
        }
        .padding(.horizontal, 24)
        .task { while !Task.isCancelled { await wait(0.5); caret.toggle() } }
    }
}
