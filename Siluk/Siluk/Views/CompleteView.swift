import SwiftUI

struct CompleteView: View {
    let onReturnHome: () -> Void

    // MARK: - Constants
    private enum LayoutConstants {
        static let horizontalPadding: CGFloat = 24
        static let accentGreen = Color(red: 0.05, green: 0.86, blue: 0.12)
        static let cardBackground = Color(red: 0.11, green: 0.11, blue: 0.118)
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            completionCardContent

            Spacer()

            returnHomeButton
                .padding(.bottom, 12)
        }
        .padding(.horizontal, LayoutConstants.horizontalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    // MARK: - View Components
    private var completionCardContent: some View {
        VStack(spacing: 16) {
            // Icon
            Image("CompleteFace")
                .resizable()
                .scaledToFit()
                .padding(60)
            // Headline
            Text("스트레칭 완료!")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white)

            // Encouragement message
            VStack(spacing: 6) {
                Text("수고하셨어요! 얼굴 근육이 한결 부드러워졌어요.")
                    .font(.body.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .multilineTextAlignment(.center)
            .padding(.bottom, 8)

            // Progress message
            VStack(spacing: 4) {
                Text("평소 쓰지 않던 근육이 움직이기 시작하면,")
                Text("자연스러운 미소가 더 쉽게 지어질 거예요.")
            }
            .font(.subheadline)
            .foregroundStyle(Color(white: 0.6))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
        }
    }

    private var returnHomeButton: some View {
        Button(action: onReturnHome) {
            Label("홈 화면으로 돌아가기", systemImage: "house")
                .fontWeight(.bold)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 19)
                .background(
                    Capsule()
                        .fill(LayoutConstants.accentGreen)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CompleteView(onReturnHome: {})
}
