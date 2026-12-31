import SwiftUI
import ARKit
import SceneKit

struct TrainingView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var faceTrackingVM: FaceTrackingViewModel
    @State private var showSettings = false
    @State private var pendingReturnHomeAfterSettingsDismiss = false
    @Bindable private var settings = AppSettings.shared

    // Diameter of the Face ID style cutout as a fraction of the shorter screen side.
    // Shared by the cutout overlay and the instruction text placed below it.
    private let cutoutFraction: CGFloat = 0.7
    private let onRoutineComplete: (() -> Void)?
    private let onReturnHome: (() -> Void)?

    init(
        customRoutine: [FaceAction]? = nil,
        onRoutineComplete: (() -> Void)? = nil,
        onReturnHome: (() -> Void)? = nil
    ) {
        _faceTrackingVM = StateObject(wrappedValue: FaceTrackingViewModel(customRoutine: customRoutine))
        self.onRoutineComplete = onRoutineComplete
        self.onReturnHome = onReturnHome
    }
    
    var body: some View {
        ZStack {
            if !faceTrackingVM.isSupported {
                unsupportedScreen
            } else if faceTrackingVM.onboardingPhase == .intro {
                OnboardingView(
                    onStart: {
                        await faceTrackingVM.proceedFromOnboardingIntro()
                    }
                )
            } else {
                // Check camera authorization status
                switch faceTrackingVM.cameraAuthorizationStatus {
                case .authorized:
                    cameraView
                case .notDetermined:
                    permissionRequestView
                case .denied, .restricted:
                    permissionDeniedView
                @unknown default:
                    permissionRequestView
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(
            isPresented: $showSettings,
            onDismiss: {
                if pendingReturnHomeAfterSettingsDismiss {
                    pendingReturnHomeAfterSettingsDismiss = false
                    faceTrackingVM.pause()
                    onReturnHome?()
                }
            }
        ) {
            SettingsView(
                onReturnHome: onReturnHome != nil ? {
                    pendingReturnHomeAfterSettingsDismiss = true
                } : nil
            )
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                faceTrackingVM.checkCameraAuthorization()
            }
        }
        .onChange(of: faceTrackingVM.isRoutineComplete) { _, isComplete in
            guard isComplete, let onRoutineComplete else { return }
            faceTrackingVM.pause()
            onRoutineComplete()
        }
    }
    
    // MARK: - Camera View
    var cameraView: some View {
        ZStack {
            // AR camera background
            ARCameraView(session: faceTrackingVM.session)
                .ignoresSafeArea()
                .onAppear { faceTrackingVM.start() }
                .onDisappear { faceTrackingVM.pause() }

            
            // MARK: center overlay, Guide Image
            if settings.showGuideImage, let action = faceTrackingVM.currentAction, !faceTrackingVM.isRoutineComplete, !faceTrackingVM.isTransitioning {
                GeometryReader { geometry in
                    // Calculate size based on the shorter side of the screen (maintains consistent size on rotation)
                    let minDimension = min(geometry.size.width, geometry.size.height)
                    let baseSize = minDimension / 2.5
                    let imageSize = baseSize * settings.guideImageScale

                    // Determine image name (based on white image usage)
                    let imageSuffix = settings.useWhiteImage ? "_white" : ""
                    let normalImageName = "\(action.currentImageName)\(imageSuffix)"
                    let highlightImageName = "\(action.currentImageName)_green"

                    ZStack {
                        // Normal image (white or default)
                        Image(normalImageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: imageSize, height: imageSize)
                            .scaleEffect(faceTrackingVM.isHolding ? 1.1 : 1.0)
                            .opacity(faceTrackingVM.isHolding ? 0 : 0.7)

                        // Green image (on success)
                        Image(highlightImageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: imageSize, height: imageSize)
                            .scaleEffect(faceTrackingVM.isHolding ? 1.1 : 1.0)
                            .opacity(faceTrackingVM.isHolding ? 0.7 : 0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: faceTrackingVM.isHolding)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: settings.guideImageScale)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: settings.useWhiteImage)
                    .transition(.scale.combined(with: .opacity))
                    .id("\(action.id)-\(action.currentSubStepIndex)-\(settings.useWhiteImage)-\(faceTrackingVM.isTutorialMode)")
                }
            }

            // Face ID style dark layer with a circular cutout in the center
            FaceCutoutOverlay(
                circleFraction: cutoutFraction,
                ringColor: .green,
                ringWidth: 6,
                ringProgress: faceTrackingVM.tutorialRingProgress,
                showRing: faceTrackingVM.showTutorialCompletionRing
            )

            // Instruction text centered right below the cutout circle
            if !faceTrackingVM.isRoutineComplete, let action = faceTrackingVM.currentAction {
                GeometryReader { geometry in
                    let diameter = min(geometry.size.width, geometry.size.height) * cutoutFraction
                    Text(faceTrackingVM.isHolding ? "얼굴 인식 완료!" : action.currentInstruction)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(faceTrackingVM.isHolding ? Color.green : Color.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .frame(maxWidth: .infinity)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: faceTrackingVM.isHolding)
                        .position(
                            x: geometry.size.width / 2,
                            y: geometry.size.height / 2 + diameter / 2 + 40
                        )
                }
                .allowsHitTesting(false)
            }

            

            //MARK: top information + bottom buttons
            VStack(alignment: .leading, spacing: 0) {
                let tutorialGoal = faceTrackingVM.currentAction?.repeatGoal ?? 3
                let tutorialCompleted = faceTrackingVM.currentAction?.completedCount ?? 0

                // Overall routine progress bar at the very top
                LinearStepProgressView(
                    currentStep: faceTrackingVM.isTutorialMode
                        ? min(tutorialCompleted + 1, tutorialGoal)
                        : faceTrackingVM.currentActionIndex + 1,
                    totalSteps: faceTrackingVM.isTutorialMode
                        ? tutorialGoal
                        : faceTrackingVM.routine.count,
                    currentAction: faceTrackingVM.currentAction,
                    leadingTitle: faceTrackingVM.isTutorialMode ? "사용법" : nil,
                    onSettingsTap: { showSettings = true }
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 20)

                // Top information text (drawn directly on the black layer)
                if let action = faceTrackingVM.currentAction {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(action.name)
                            .font(.largeTitle)
                            .fontWeight(.heavy)
                            .foregroundStyle(.white)

                        Text(action.actionDescription)
                            .font(.headline)
                            .foregroundStyle(.white)

                        Text("팁: \(action.recognitionTip)")
                            .foregroundStyle(.gray)
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }

                Spacer()

                // Bottom buttons
                if faceTrackingVM.isTutorialMode {
                    HStack {
                        Spacer()

                        Button {
                            faceTrackingVM.skipTutorial()
                        } label: {
                            Text("사용법 건너뛰기")
                                .font(.subheadline)
                                .underline()
                                .foregroundStyle(.white.opacity(0.75))
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                } else {
                    HStack {
                        Spacer()

                        // Skip button - right
                        Button(action: {
                            withAnimation(.easeInOut) { faceTrackingVM.skipCurrentAction() }
                        }){
                            Text("건너뛰기")
                                .fontWeight(.semibold)
                                .padding(.vertical, 20)
                                .padding(.horizontal, 20)
                                .background(
                                    RoundedRectangle(cornerRadius: 45)
                                        .fill(Color.accentColor)
                                )
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(20)
                }
            }
            
            if faceTrackingVM.isRoutineComplete && onRoutineComplete == nil {
                CompleteView(onReturnHome: {
                    faceTrackingVM.restartRoutine()
                })
                .transition(.move(edge: .trailing))
            }
        }
    }
    
    private var unsupportedScreen: some View {
        VStack(spacing: 20) {
            Image(systemName: "faceid")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text("얼굴 인식을 지원하지 않는 기기입니다")
                .font(.title2.bold())
            Text(faceTrackingVM.statusMessage)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
    
    // MARK: - Permission Request View
    private var permissionRequestView: some View {
        VStack(spacing: 30) {
            Image(systemName: "camera.fill")
                .font(.system(size: 80))
                .foregroundColor(.accentColor)
            
            VStack(spacing: 12) {
                Text("카메라 접근 권한이 필요합니다")
                    .font(.title.bold())

                Text("이 앱은 얼굴 인식을 통해 얼굴 운동을 안내합니다. 계속하려면 카메라 접근을 허용해 주세요.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: {
                Task {
                    await faceTrackingVM.requestCameraPermission()
                }
            }) {
                Text("카메라 접근 허용")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 32)
                    .background(Color.accentColor)
                    .cornerRadius(12)
            }
        }
        .padding(40)
    }
    
    // MARK: - Permission Denied View
    private var permissionDeniedView: some View {
        VStack(spacing: 30) {
            Image(systemName: "camera.fill.badge.exclamationmark")
                .font(.system(size: 80))
                .foregroundColor(.red)
            
            VStack(spacing: 12) {
                Text("카메라 접근이 거부되었습니다")
                    .font(.title.bold())

                Text("이 앱을 사용하려면 설정에서 카메라 접근을 허용해 주세요.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: {
                // Open app settings
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }) {
                Text("설정 열기")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 32)
                    .background(Color.accentColor)
                    .cornerRadius(12)
            }
        }
            .padding(40)
    }
}

// MARK: - Face ID Style Cutout Overlay
/// A dark layer covering the whole screen with a circular hole punched in the
/// center, mimicking iOS Face ID enrollment. The camera behind shows through the hole.
struct FaceCutoutOverlay: View {
    /// Diameter of the circular hole as a fraction of the shorter screen side.
    var circleFraction: CGFloat = 1
    /// Vertical offset from the center of the screen for the circular hole.
    var verticalOffset: CGFloat = 0
    /// Fill color / opacity of the surrounding mask.
    var overlayColor: Color = .black.opacity(0.9)
    /// Ring drawn around the cutout edge.
    var ringColor: Color = .green
    var ringWidth: CGFloat = 6
    /// Clockwise trim progress of the edge ring (0.0 ... 1.0).
    var ringProgress: CGFloat = 0
    /// Controls visibility of the edge ring.
    var showRing: Bool = false

    var body: some View {
        GeometryReader { geometry in
            let diameter = min(geometry.size.width, geometry.size.height) * circleFraction
            let center = CGPoint(
                x: geometry.size.width / 2,
                y: geometry.size.height / 2 + verticalOffset
            )

            ZStack {
                // Dark mask with the circle cut out (even-odd rule punches the hole)
                overlayColor
                    .mask {
                        Rectangle()
                            .overlay {
                                Circle()
                                    .frame(width: diameter, height: diameter)
                                    .position(center)
                                    .blendMode(.destinationOut)
                            }
                            .compositingGroup()
                    }

                // Clockwise edge ring around the cutout (starts at 12 o'clock)
                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(
                        ringColor,
                        style: StrokeStyle(lineWidth: ringWidth, lineCap: .round)
                    )
                    .frame(width: diameter, height: diameter)
                    .rotationEffect(.degrees(-90))
                    .position(center)
                    .opacity(showRing ? 1 : 0)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Preview
/// Renders the real camera screen. In the canvas the AR feed shows as a blank
/// background (ARKit needs a device), but the overlay design and live sample data
/// from FaceTrackingViewModel's default routine render exactly as in the app.
#Preview("Camera Screen") {
    TrainingView().cameraView
}


