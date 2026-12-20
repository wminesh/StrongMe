import SwiftUI

// MARK: - Suggested Workout View (2-Tap Flow: Open -> Start)

struct WorkoutRecommendationView: View {
    @Bindable var store: WorkoutStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var suggestion: SuggestedWorkout? {
        store.suggestedWorkout()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let suggestion {
                    // Tap 2 Target: Prominent "Start Workout" Action Button
                    Button {
                        startWorkout(suggestion)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 18, weight: .bold))
                            Text("Start Workout (\(suggestion.exercises.count) Exercises)")
                                .font(.system(size: 18, weight: .heavy))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(IronSignalTheme.signalOrange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: IronSignalTheme.signalOrange.opacity(0.35), radius: 8, y: 4)
                    }
                    .buttonStyle(.plain)

                    // Plain Text Rationale / Selection Logic Explanation
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SELECTION LOGIC")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))

                        Text(suggestion.rationale)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.primary)

                        if let longest = suggestion.longestUntrainedMuscleGroup {
                            let lastText = store.lastTrainedDescription(for: longest)
                            Text("Longest untrained: \(longest) (\(lastText))")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(IronSignalTheme.recordGold)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(IronSignalTheme.cardSurface(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
                    )

                    // Target Muscle Groups Plain Text Tag Row
                    if !suggestion.targetMuscleGroups.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("TARGET MUSCLE GROUPS")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))

                            FlowLayout(spacing: 8) {
                                ForEach(suggestion.targetMuscleGroups, id: \.self) { muscle in
                                    let lastText = store.lastTrainedDescription(for: muscle)
                                    Text("\(muscle): \(lastText)")
                                        .font(.system(size: 12, weight: .bold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(IronSignalTheme.signalOrange.opacity(0.15))
                                        .foregroundStyle(IronSignalTheme.signalOrange)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Exercise Cards List
                    VStack(alignment: .leading, spacing: 12) {
                        Text("EXERCISES FROM YOUR TEMPLATES")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))

                        ForEach(suggestion.exercises) { item in
                            suggestedExerciseCard(item)
                        }
                    }

                    // Repeat Bottom Start Button for Convenience
                    Button {
                        startWorkout(suggestion)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 16, weight: .bold))
                            Text("Start Workout")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(IronSignalTheme.signalOrange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)

                } else {
                    // Empty state if user has no templates
                    VStack(spacing: 16) {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 40))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .padding(.top, 40)

                        Text("No Templates Available")
                            .font(.system(size: 18, weight: .bold))

                        Text("Workout suggestions come exclusively from your workout templates so they match what your gym supports. Create or restore a template in the Templates tab to see suggested workouts.")
                            .font(.subheadline)
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(IronSignalTheme.cardSurface(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Spacer().frame(height: 30)
            }
            .padding(16)
        }
        .background(IronSignalTheme.background(for: colorScheme))
        .navigationTitle("Suggested Workout")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
        }
    }

    // MARK: - Plain Text Exercise Card

    private func suggestedExerciseCard(_ item: SuggestedExerciseItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.exerciseName)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.primary)

                    HStack(spacing: 6) {
                        Text("\(item.plannedSets) sets planned")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))

                        if let source = item.sourceTemplateName {
                            Text("• From \"\(source)\"")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                .lineLimit(1)
                        }
                    }
                }

                Spacer()

                Text(item.equipment)
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(IronSignalTheme.coolCyan.opacity(0.15))
                    .foregroundStyle(IronSignalTheme.coolCyan)
                    .clipShape(Capsule())
            }

            Divider()

            // Plain text last-hit info & untrained longest indicator
            HStack(spacing: 8) {
                Text(item.lastTrainedText)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(IronSignalTheme.signalOrange)

                if item.isUntrainedLongest {
                    Text("• Untrained longest")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(IronSignalTheme.recordGold)
                }

                Spacer()
            }
        }
        .padding(14)
        .background(IronSignalTheme.cardSurface(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    item.isUntrainedLongest ? IronSignalTheme.recordGold.opacity(0.4) : IronSignalTheme.cardBorder(for: colorScheme),
                    lineWidth: 1
                )
        )
    }

    // MARK: - Tap 2 Handler

    private func startWorkout(_ suggestion: SuggestedWorkout) {
        store.startSuggestedWorkout(suggestion)
        dismiss()
    }
}

// MARK: - FlowLayout Helper for Tag Chips

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > width && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }

        return CGSize(width: width, height: currentY + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX: CGFloat = bounds.minX
        var currentY: CGFloat = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX && currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: .unspecified)
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}
