import SwiftUI

// MARK: - Workout Summary Celebration

struct DeckSummaryCard: View {
    let store: WorkoutStore
    let onFinish: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var workout: Workout {
        store.activeWorkout ?? store.showSavedSummary ?? Workout()
    }
    
    var progress: WorkoutLogic.WorkoutProgress {
        WorkoutLogic.calculateProgress(workout: workout)
    }
    
    var totalVolume: Double {
        WorkoutLogic.totalVolume(for: workout, unit: store.weightUnit)
    }
    
    var recaps: [WorkoutLogic.ExerciseSummaryRecap] {
        WorkoutLogic.buildSummaryRecaps(
            workout: workout,
            exercises: store.exercises,
            pastWorkouts: store.workouts,
            unit: store.weightUnit
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("WORKOUT COMPLETE")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(IronSignalTheme.signalGreen)
                    
                    Text(workout.name.isEmpty ? "Workout Summary" : workout.name)
                        .font(.system(size: 26, weight: .heavy))
                        .foregroundStyle(.primary)
                }
                .padding(.top, 8)
                
                // Key Metrics
                HStack(spacing: 12) {
                    MetricBox(
                        title: "DURATION",
                        value: store.elapsedText(from: workout.startedAt)
                    )
                    
                    MetricBox(
                        title: "VOLUME",
                        value: "\(Int(totalVolume)) \(store.weightUnit.rawValue)"
                    )
                    
                    MetricBox(
                        title: "SETS DONE",
                        value: "\(progress.completedSets)/\(progress.totalSets)"
                    )
                }
                
                Divider()
                
                // Recap per exercise (Records in Gold)
                Text("EXERCISE RECAP")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                
                VStack(spacing: 10) {
                    ForEach(recaps) { recap in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 8) {
                                    Text(recap.exerciseName)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(.primary)
                                    
                                    if recap.isRecord {
                                        HStack(spacing: 3) {
                                            Image(systemName: "trophy.fill")
                                            Text("PR")
                                        }
                                        .font(.system(size: 10, weight: .heavy))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(IronSignalTheme.recordGold)
                                        .foregroundStyle(.black)
                                        .clipShape(Capsule())
                                    }
                                }
                                
                                Text("\(recap.completedSetsCount) of \(recap.plannedSetsCount) sets completed")
                                    .font(.caption)
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            }
                            
                            Spacer()
                            
                            Text(recap.bestSetSummary)
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundStyle(recap.isRecord ? IronSignalTheme.recordGold : .primary)
                        }
                        .padding(14)
                        .background(colorScheme == .dark ? Color(white: 0.16) : Color(white: 0.94))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                
                // Finish button
                Button(action: onFinish) {
                    Text("Save & Return Home")
                        .font(.system(size: 18, weight: .heavy))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(IronSignalTheme.signalOrange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .padding(.top, 10)
            }
            .padding(20)
        }
        .background(IronSignalTheme.cardSurface(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

struct MetricBox: View {
    let title: String
    let value: String
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .heavy))
                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
            Text(value)
                .font(.system(size: 16, weight: .heavy, design: .monospaced))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(colorScheme == .dark ? Color(white: 0.16) : Color(white: 0.94))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
