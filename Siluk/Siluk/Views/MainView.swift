import SwiftUI

enum MainRoute: Hashable {
    case training(UUID)
    case complete
}

struct MainView: View {
    @Bindable private var settings = AppSettings.shared
    @State private var showSettings = false
    @State private var showRoutineSheet = false
    @State private var pendingStartAfterSheetDismiss = false
    @State private var navigationPath: [MainRoute] = []

    // MARK: - Constants
    private enum LayoutConstants {
        static let horizontalPadding: CGFloat = 24
        static let cutoutFraction: CGFloat = 0.68
        static let cutoutVerticalOffsetRatio: CGFloat = -0.13
        static let accentGreen = Color(red: 0.05, green: 0.86, blue: 0.12)
        static let sheetBackground = Color(red: 0.11, green: 0.11, blue: 0.118)
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                // Full-screen layer: Character + FaceCutoutOverlay + Text below circle
                GeometryReader { fullGeometry in
                    let diameter = min(fullGeometry.size.width, fullGeometry.size.height) * LayoutConstants.cutoutFraction
                    let verticalOffset = fullGeometry.size.height * LayoutConstants.cutoutVerticalOffsetRatio
                    let center = CGPoint(
                        x: fullGeometry.size.width / 2,
                        y: fullGeometry.size.height / 2 + verticalOffset
                    )
                    let circleBottomY = center.y + (diameter / 2)

                    ZStack(alignment: .top) {
                        Color.black

                        // Center character image framed inside FaceCutoutOverlay's circle
                        Circle()
                            .fill(Color.white)
                            .frame(width: diameter, height: diameter)
                            .position(center)

                        Image("SmileFace")
                            .resizable()
                            .scaledToFill()
                            .frame(width: diameter * 1.03, height: diameter * 1.03)
                            .position(center)

                        FaceCutoutOverlay(
                            circleFraction: LayoutConstants.cutoutFraction,
                            verticalOffset: verticalOffset,
                            overlayColor: .black
                        )

                        cutoutAccentMarks(center: center, radius: diameter / 2)

                        titleSection
                            .padding(.horizontal, LayoutConstants.horizontalPadding)
                            .padding(.top, circleBottomY + 46)
                    }
                }
                .ignoresSafeArea()

                // Safe-area layer: Top navigation header & Bottom routine CTA
                VStack(spacing: 0) {
                    topTitleSection
                        .padding(.top, 8)

                    Spacer()

                    routineSummarySection
                        .padding(.bottom, 16)

                    startButton
                        .padding(.bottom, 12)
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
            }
            .background(Color.black.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .preferredColorScheme(.dark)
            .navigationDestination(for: MainRoute.self) { route in
                switch route {
                case .training(let sessionID):
                    TrainingView(
                        customRoutine: settings.configuredRoutine,
                        onRoutineComplete: {
                            if navigationPath.last != .complete {
                                navigationPath.append(.complete)
                            }
                        },
                        onReturnHome: {
                            navigationPath.removeAll()
                        }
                    )
                    .id(sessionID)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationBarBackButtonHidden(true)
                    .preferredColorScheme(.light)

                case .complete:
                    CompleteView(
                        onReturnHome: {
                            navigationPath.removeAll()
                        }
                    )
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationBarBackButtonHidden(true)
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .preferredColorScheme(.light)
        }
        .sheet(
            isPresented: $showRoutineSheet,
            onDismiss: {
                if pendingStartAfterSheetDismiss {
                    pendingStartAfterSheetDismiss = false
                    startTraining()
                }
            }
        ) {
            RoutineSelectionSheet(
                onStart: {
                    pendingStartAfterSheetDismiss = true
                    showRoutineSheet = false
                }
            )
            .presentationDetents([.fraction(0.9)])
            .presentationCornerRadius(32)
            .presentationDragIndicator(.hidden)
            .presentationBackground(LayoutConstants.sheetBackground)
            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Navigation
    private func startTraining() {
        guard !settings.configuredRoutine.isEmpty else { return }
        navigationPath.append(.training(UUID()))
    }

    // MARK: - Decorative Accent Marks Around Cutout
    private func cutoutAccentMarks(center: CGPoint, radius: CGFloat) -> some View {
        ZStack {
            // Top-right 3 accent lines
            Capsule()
                .fill(LayoutConstants.accentGreen)
                .frame(width: 23, height: 5.5)
                .rotationEffect(.degrees(-63))
                .position(
                    x: center.x + radius * 0.96,
                    y: center.y - radius * 0.78
                )

            Capsule()
                .fill(LayoutConstants.accentGreen)
                .frame(width: 28, height: 5.5)
                .rotationEffect(.degrees(-28))
                .position(
                    x: center.x + radius * 1.10,
                    y: center.y - radius * 0.64
                )

            Capsule()
                .fill(LayoutConstants.accentGreen)
                .frame(width: 15, height: 5.5)
                .position(
                    x: center.x + radius * 1.12,
                    y: center.y - radius * 0.49
                )

            // Left 2 accent lines
            Capsule()
                .fill(LayoutConstants.accentGreen)
                .frame(width: 15, height: 5.5)
                .rotationEffect(.degrees(4))
                .position(
                    x: center.x - radius * 1.18,
                    y: center.y + radius * 0.22
                )

            Capsule()
                .fill(LayoutConstants.accentGreen)
                .frame(width: 21, height: 5.5)
                .rotationEffect(.degrees(-24))
                .position(
                    x: center.x - radius * 1.17,
                    y: center.y + radius * 0.36
                )
        }
        .allowsHitTesting(false)
    }

    // MARK: - View Components
    private var topTitleSection: some View {
        HStack(alignment: .center, spacing: 0) {
            HStack(alignment: .bottom, spacing: 2) {
                Text("실룩")
                    .font(.system(size: 30, weight: .heavy))
                    .tracking(-1)
                    .foregroundStyle(.white)

                Circle()
                    .fill(LayoutConstants.accentGreen)
                    .frame(width: 7, height: 7)
                    .padding(.bottom, 6)
            }

            Spacer()

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 23, weight: .regular))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }

    private var titleSection: some View {
        VStack(spacing: 0) {
            Text("오늘의 얼굴 운동")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(LayoutConstants.accentGreen)
                .padding(.bottom, 10)

            Text("오늘도 실룩해 볼까요?")
                .font(.system(size: 30, weight: .heavy))
                .tracking(-0.8)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.bottom, 14)

            Text("가볍게 윙크부터 시작해요.")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Color(white: 0.56))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var routineSummarySection: some View {
        Button {
            showRoutineSheet = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "list.bullet")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(white: 0.55))

                HStack(spacing: 6) {
                    Text("\(settings.configuredRoutine.count)가지 동작")
                        .foregroundStyle(.white)
                    Text("·")
                        .foregroundStyle(Color(white: 0.55))
                    Text("각 \(settings.routineRepeatGoal)회")
                        .foregroundStyle(.white)
                }
                .font(.system(size: 16, weight: .semibold))
                .monospacedDigit()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(white: 0.55))
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var startButton: some View {
        let isEmpty = settings.configuredRoutine.isEmpty

        return Button {
            startTraining()
        } label: {
            Text("오늘의 운동 시작")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 19)
                .background(
                    Capsule()
                        .fill(LayoutConstants.accentGreen)
                )
        }
        .buttonStyle(.plain)
        .disabled(isEmpty)
        .opacity(isEmpty ? 0.35 : 1.0)
    }
}

#Preview {
    MainView()
}
