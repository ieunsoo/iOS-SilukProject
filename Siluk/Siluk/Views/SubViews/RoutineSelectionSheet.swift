import SwiftUI

struct RoutineSelectionSheet: View {
    @Bindable var settings = AppSettings.shared
    @Environment(\.dismiss) private var dismiss

    var onStart: () -> Void = {}

    // MARK: - Constants
    private enum Style {
        static let horizontalPadding: CGFloat = 24
        static let backgroundColor = Color(red: 0.11, green: 0.11, blue: 0.118)
        static let accentGreen = Color(red: 0.05, green: 0.86, blue: 0.12)
        static let secondaryText = Color(white: 0.60)
        static let unselectedNumber = Color(white: 0.35)
        static let unselectedTitle = Color(white: 0.42)
        static let stepperBackground = Color(white: 0.18)
    }

    private let allActions = FaceAction.defaultRoutine

    var body: some View {
        VStack(spacing: 0) {
            headerSection
                .padding(.top, 24)
                .padding(.bottom, 12)

            repeatGoalSection
                .padding(.bottom, 10)

            actionChecklistSection

            footerNoteSection
                .padding(.top, 12)
                .padding(.bottom, 16)

            startButton
                .padding(.bottom, 10)
        }
        .padding(.horizontal, Style.horizontalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Style.backgroundColor.ignoresSafeArea())
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .center) {
            Text("오늘의 운동 순서")
                .font(.system(size: 24, weight: .heavy))
                .tracking(-0.6)
                .foregroundStyle(.white)

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(Style.secondaryText)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Repeat Goal Controls
    private var repeatGoalSection: some View {
        HStack(alignment: .center) {
            HStack(spacing: 0) {
                Text("한 동작에 ")
                    .foregroundStyle(Style.secondaryText)
                Text("\(settings.routineRepeatGoal)회")
                    .fontWeight(.bold)
                    .foregroundStyle(Style.accentGreen)
                Text("씩 진행해요.")
                    .foregroundStyle(Style.secondaryText)
            }
            .font(.system(size: 15))
            .monospacedDigit()

            Spacer()

            HStack(spacing: 0) {
                Button {
                    if settings.routineRepeatGoal > AppSettings.minRepeatGoal {
                        settings.routineRepeatGoal -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(
                            settings.routineRepeatGoal > AppSettings.minRepeatGoal
                                ? Color.white
                                : Style.unselectedNumber
                        )
                        .frame(width: 34, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(settings.routineRepeatGoal <= AppSettings.minRepeatGoal)

                Rectangle()
                    .fill(Color.white.opacity(0.14))
                    .frame(width: 1, height: 14)

                Button {
                    if settings.routineRepeatGoal < AppSettings.maxRepeatGoal {
                        settings.routineRepeatGoal += 1
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(
                            settings.routineRepeatGoal < AppSettings.maxRepeatGoal
                                ? Color.white
                                : Style.unselectedNumber
                        )
                        .frame(width: 34, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(settings.routineRepeatGoal >= AppSettings.maxRepeatGoal)
            }
            .background(
                Capsule()
                    .fill(Style.stepperBackground)
            )
        }
    }

    // MARK: - Checklist (All 12 items visible without scrolling)
    private var actionChecklistSection: some View {
        VStack(spacing: 0) {
            ForEach(Array(allActions.enumerated()), id: \.element.id) { index, action in
                let isSelected = settings.selectedActionIDs.contains(action.id)

                VStack(spacing: 0) {
                    Button {
                        toggleSelection(for: action.id)
                    } label: {
                        HStack(spacing: 12) {
                            Text(String(format: "%02d", index + 1))
                                .font(.system(size: 15, weight: .bold))
                                .monospacedDigit()
                                .foregroundStyle(isSelected ? Style.accentGreen : Style.unselectedNumber)
                                .frame(width: 24, alignment: .leading)

                            Text(action.name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(isSelected ? .white : Style.unselectedTitle)

                            Spacer()

                            checkboxView(isSelected: isSelected)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    Rectangle()
                        .fill(Color.white.opacity(0.09))
                        .frame(height: 1)
                }
                .frame(maxHeight: .infinity)
            }
        }
        .frame(maxHeight: .infinity)
    }

    private func checkboxView(isSelected: Bool) -> some View {
        ZStack {
            if isSelected {
                Circle()
                    .fill(Style.accentGreen)
                    .frame(width: 22, height: 22)

                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.black)
            } else {
                Circle()
                    .strokeBorder(Color(white: 0.32), lineWidth: 1.5)
                    .frame(width: 22, height: 22)
            }
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }

    // MARK: - Footer & Start Button
    private var footerNoteSection: some View {
        Text("윙크와 입 좌우 움직이기는 양쪽을 모두 하면 한 번으로 세요.")
            .font(.system(size: 13.5, weight: .regular))
            .foregroundStyle(Color(white: 0.56))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var startButton: some View {
        let isEmpty = settings.configuredRoutine.isEmpty

        return Button {
            onStart()
        } label: {
            Text("오늘의 운동 시작")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    Capsule()
                        .fill(Style.accentGreen)
                )
        }
        .buttonStyle(.plain)
        .disabled(isEmpty)
        .opacity(isEmpty ? 0.35 : 1.0)
    }

    // MARK: - Actions
    private func toggleSelection(for actionID: String) {
        var updated = settings.selectedActionIDs
        if let existingIndex = updated.firstIndex(of: actionID) {
            updated.remove(at: existingIndex)
        } else {
            updated.append(actionID)
        }
        settings.selectedActionIDs = updated
    }
}

#Preview {
    RoutineSelectionSheet()
        .preferredColorScheme(.dark)
}
