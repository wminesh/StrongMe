import SwiftUI

// MARK: - Home Screen

struct WorkoutHomeScreen: View {
    let store: WorkoutStore
    @Binding var selectedTab: Int
    @Binding var selectedHistoryWorkout: Workout?
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingNewTemplate = false
    @State private var showingRecommender = false
    @State private var selectedDetailTemplate: WorkoutTemplate? = nil
    @State private var selectedEditTemplate: WorkoutTemplate? = nil

    var lastWorkout: Workout? {
        store.workouts.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Top to bottom per specification:
                
                // 1. Start Workout / Resume Card (Signal orange, full width in thumb zone)
                if let active = store.activeWorkout {
                    Button {
                        store.resumeWorkout()
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "play.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("RESUME SESSION")
                                    .font(.system(size: 11, weight: .heavy))
                                    .foregroundStyle(Color.white.opacity(0.85))
                                
                                Text(active.name.isEmpty ? "Session in progress" : active.name)
                                    .font(.system(size: 19, weight: .heavy))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                
                                let progress = WorkoutLogic.calculateProgress(workout: active)
                                Text("\(store.elapsedText(from: active.startedAt)) • \(progress.completedSets) of \(progress.totalSets) sets done")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Color.white.opacity(0.9))
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(Color.white.opacity(0.8))
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(IronSignalTheme.signalOrange)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .shadow(color: IronSignalTheme.signalOrange.opacity(0.35), radius: 8, y: 4)
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        store.startWorkout()
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "play.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Quick Start")
                                    .font(.system(size: 18, weight: .heavy))
                                    .foregroundStyle(.white)
                                Text("Log a session without a template")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Color.white.opacity(0.85))
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(Color.white.opacity(0.8))
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(IronSignalTheme.signalOrange)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .shadow(color: IronSignalTheme.signalOrange.opacity(0.35), radius: 8, y: 4)
                    }
                    .buttonStyle(.plain)
                }

                // Suggested Workout Card (Tap 1: Open "Suggested workout")
                let suggestion = store.suggestedWorkout()

                Button {
                    showingRecommender = true
                } label: {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("SUGGESTED WORKOUT")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            Spacer()
                            HStack(spacing: 4) {
                                Text("Suggested Workout")
                                    .font(.system(size: 11, weight: .bold))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .foregroundStyle(IronSignalTheme.signalOrange)
                        }

                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(IronSignalTheme.signalOrange.opacity(0.18))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "sparkles")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(IronSignalTheme.signalOrange)
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                if let suggestion {
                                    Text(suggestion.targetMuscleGroups.joined(separator: ", "))
                                        .font(.system(size: 16, weight: .heavy))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)

                                    if let longest = suggestion.longestUntrainedMuscleGroup {
                                        let lastText = store.lastTrainedDescription(for: longest)
                                        Text("\(longest): \(lastText)")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(IronSignalTheme.recordGold)
                                    } else {
                                        Text("\(suggestion.exercises.count) exercises ready")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                    }
                                } else {
                                    Text("Ready-made workout")
                                        .font(.system(size: 16, weight: .heavy))
                                        .foregroundStyle(.primary)

                                    Text("Tap to view suggestion")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                }
                            }

                            Spacer()

                            Text("View")
                                .font(.system(size: 12, weight: .heavy))
                                .padding(.horizontal, 14)
                                .frame(height: 32)
                                .background(IronSignalTheme.signalOrange)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(16)
                    .background(IronSignalTheme.cardSurface(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)

                // Templates Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("ROUTINES & TEMPLATES")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        
                        Spacer()

                        Button {
                            store.restoreDefaultTemplates()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.counterclockwise")
                                Text("Defaults")
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        }

                        Button {
                            showingNewTemplate = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                Text("New Routine")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(IronSignalTheme.signalOrange)
                        }
                    }

                    if store.templates.isEmpty {
                        VStack(spacing: 10) {
                            Text("No routines created yet")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            
                            Button {
                                showingNewTemplate = true
                            } label: {
                                Text("+ Create your first routine")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(IronSignalTheme.signalOrange)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(IronSignalTheme.cardSurface(for: colorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
                        )
                    } else {
                        VStack(spacing: 12) {
                            ForEach(store.templates) { template in
                                TemplateCardView(
                                    template: template,
                                    store: store,
                                    onStart: {
                                        store.startWorkout(from: template)
                                    },
                                    onSelect: {
                                        selectedDetailTemplate = template
                                    },
                                    onEdit: {
                                        selectedEditTemplate = template
                                    }
                                )
                            }
                        }
                    }
                }
                
                // 2. Last workout card (name, date, duration, exercises, Copy to new workout)
                if let last = lastWorkout {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("PREVIOUS SESSION")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            Spacer()
                            Text(last.startedAt, format: .dateTime.weekday().month().day())
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            Menu {
                                Button(role: .destructive) {
                                    store.deleteWorkout(id: last.id)
                                } label: {
                                    Label("Delete Workout", systemImage: "trash")
                                }
                            } label: {
                                Image(systemName: "ellipsis")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                    .frame(width: 24, height: 24)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(last.name.isEmpty ? "Session" : last.name)
                                .font(.system(size: 20, weight: .heavy))
                                .foregroundStyle(.primary)
                            
                            let exNames = last.exercises.compactMap { store.exercise(for: $0.exerciseID)?.name }
                            Text(exNames.joined(separator: ", "))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                .lineLimit(2)
                        }
                        
                        HStack {
                            if let end = last.endedAt {
                                let durationMin = max(1, Int(end.timeIntervalSince(last.startedAt)) / 60)
                                Label("\(durationMin) min", systemImage: "clock")
                                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            }
                            
                            Label("\(last.completedSets) sets", systemImage: "dumbbell")
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            
                            Spacer()
                            
                            Button {
                                store.startWorkout(copy: last)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "doc.on.doc")
                                    Text("Repeat session")
                                }
                                .font(.system(size: 13, weight: .bold))
                                .padding(.horizontal, 12)
                                .frame(height: 36)
                                .background(IronSignalTheme.pillSurface(for: colorScheme))
                                .foregroundStyle(.primary)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(18)
                    .background(IronSignalTheme.cardSurface(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
                    )
                    .contextMenu {
                        Button(role: .destructive) {
                            store.deleteWorkout(id: last.id)
                        } label: {
                            Label("Delete Workout", systemImage: "trash")
                        }
                    }
                }
                
                if lastWorkout == nil {
                    // Empty state
                    VStack(spacing: 12) {
                        Image(systemName: "figure.strengthtraining.traditional")
                            .font(.system(size: 48))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .padding(.top, 40)
                        
                        Text("No sessions recorded yet")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("Tap Quick Start above to begin your first training session.")
                            .font(.subheadline)
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
            }
            .padding(16)
        }
        .background(IronSignalTheme.background(for: colorScheme))
        .sheet(isPresented: $showingNewTemplate) {
            TemplateEditorView(store: store)
        }
        .sheet(item: $selectedDetailTemplate) { template in
            TemplateDetailSheet(
                template: template,
                store: store,
                onStart: {
                    store.startWorkout(from: template)
                },
                onEdit: {
                    selectedEditTemplate = template
                }
            )
        }
        .sheet(item: $selectedEditTemplate) { template in
            TemplateEditorView(store: store, initialTemplate: template)
        }
        .sheet(isPresented: $showingRecommender) {
            NavigationStack {
                WorkoutRecommendationView(store: store)
            }
        }
    }
}

// MARK: - Mini Bar (56 px tall strip above tab bar)

struct WorkoutMiniBar: View {
    let store: WorkoutStore
    @Environment(\.colorScheme) private var colorScheme

    var activeWorkout: Workout? {
        store.activeWorkout
    }

    var body: some View {
        if let workout = activeWorkout {
            Button {
                store.resumeWorkout()
            } label: {
                HStack(spacing: 12) {
                    // Pulsing timer icon
                    Image(systemName: "timer")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(IronSignalTheme.signalOrange)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(workout.name.isEmpty ? "Session in progress" : workout.name)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        
                        HStack(spacing: 6) {
                            Text(store.elapsedText(from: workout.startedAt))
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            
                            // Rest countdown in Cool cyan if active
                            if let restText = store.restText {
                                Text("•")
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                
                                HStack(spacing: 3) {
                                    Image(systemName: "hourglass")
                                        .font(.system(size: 10))
                                    Text(restText)
                                        .font(.system(size: 12, weight: .heavy, design: .monospaced))
                                }
                                .foregroundStyle(IronSignalTheme.coolCyan)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Resume button
                    Text("Resume")
                        .font(.system(size: 13, weight: .heavy))
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(IronSignalTheme.signalOrange)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 16)
                .frame(height: 56)
                .background(IronSignalTheme.cardSurface(for: colorScheme))
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(IronSignalTheme.cardBorder(for: colorScheme)),
                    alignment: .top
                )
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Progress Header (Fixed Two-Tier Layout)

struct WorkoutProgressHeader: View {
    let store: WorkoutStore
    var onSaveWorkout: (() -> Void)? = nil
    var onSaveTemplate: (() -> Void)? = nil
    var onDiscard: (() -> Void)? = nil
    @Environment(\.colorScheme) private var colorScheme

    var workout: Workout {
        store.activeWorkout ?? Workout()
    }
    
    var progress: WorkoutLogic.WorkoutProgress {
        WorkoutLogic.calculateProgress(workout: workout)
    }

    var body: some View {
        VStack(spacing: 8) {
            // Tier 1: Main Action Bar
            // Left: Home Chevron | Right: Options Menu & Finish Button
            HStack(alignment: .center) {
                // Home Chevron Button
                Button {
                    store.minimizeWorkout()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                        Text("Home")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundStyle(IronSignalTheme.signalOrange)
                    .frame(height: 36)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                Spacer()

                // Finish Menu (Pill in Signal Orange, fixed size and never clipped!)
                Menu {
                    Button {
                        if let onSaveWorkout {
                            onSaveWorkout()
                        } else {
                            saveWorkoutAction()
                        }
                    } label: {
                        Label("Save Workout", systemImage: "checkmark.circle")
                    }

                    Button {
                        if let onSaveTemplate {
                            onSaveTemplate()
                        } else {
                            saveTemplateAction()
                        }
                    } label: {
                        Label("Save Template", systemImage: "doc.badge.plus")
                    }

                    Button(role: .destructive) {
                        onDiscard?()
                    } label: {
                        Label("Discard", systemImage: "trash")
                    }
                } label: {
                    Text("Finish")
                        .font(.system(size: 15, weight: .heavy))
                        .padding(.horizontal, 16)
                        .frame(height: 34)
                        .background(IronSignalTheme.signalOrange)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                        .shadow(color: IronSignalTheme.signalOrange.opacity(0.3), radius: 4, y: 2)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            
            // Tier 2: Sub-bar (Progress details + quick controls)
            HStack(alignment: .center) {
                // Ratio indicator & elapsed timer
                HStack(spacing: 6) {
                    Circle()
                        .fill(progress.completedSets == progress.totalSets && progress.totalSets > 0 ? IronSignalTheme.signalGreen : IronSignalTheme.signalOrange)
                        .frame(width: 7, height: 7)
                    
                    Text("\(progress.completedSets) of \(progress.totalSets) sets • \(progress.exercisesRatioText) exercises")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(.primary)
                    
                    Text("•")
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                    
                    Text(store.elapsedText(from: workout.startedAt))
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                }
                
                Spacer()
                
                // Quick toggles: Unit & Theme
                HStack(spacing: 8) {
                    // kg / lb toggle
                    Button {
                        store.weightUnit = (store.weightUnit == .kilograms ? .pounds : .kilograms)
                        store.save(debounced: true)
                    } label: {
                        Text(store.weightUnit.rawValue.uppercased())
                            .font(.system(size: 11, weight: .heavy, design: .monospaced))
                            .frame(width: 32, height: 24)
                            .background(IronSignalTheme.pillSurface(for: colorScheme))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                    
                    // Theme toggle
                    Button {
                        toggleTheme()
                    } label: {
                        Image(systemName: store.themeMode == .dark ? "moon.stars.fill" : "sun.max.fill")
                            .font(.system(size: 13, weight: .bold))
                            .frame(width: 24, height: 24)
                            .foregroundStyle(store.themeMode == .dark ? IronSignalTheme.coolCyan : IronSignalTheme.signalOrange)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            
            // Tier 3: Overall completion bar (Green fill)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(IronSignalTheme.secondaryText(for: colorScheme).opacity(0.15))
                        .frame(height: 3)
                    
                    Capsule()
                        .fill(IronSignalTheme.signalGreen)
                        .frame(width: max(0, geo.size.width * progress.fraction), height: 3)
                        .animation(.easeInOut(duration: 0.25), value: progress.fraction)
                }
            }
            .frame(height: 3)
            .padding(.horizontal, 16)
            .padding(.bottom, 6)
        }
        .padding(.top, 4)
        .background(
            IronSignalTheme.cardSurface(for: colorScheme)
                .ignoresSafeArea(edges: .top)
        )
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(IronSignalTheme.cardBorder(for: colorScheme)),
            alignment: .bottom
        )
    }
    
    private func toggleTheme() {
        if store.themeMode == .dark {
            store.themeMode = .light
        } else {
            store.themeMode = .dark
        }
        store.save()
    }

    private func saveWorkoutAction() {
        guard var workout = store.activeWorkout else { return }
        let hasCompleted = workout.exercises.contains { $0.sets.contains { $0.completed } }
        if !hasCompleted {
            for eIdx in workout.exercises.indices {
                for sIdx in workout.exercises[eIdx].sets.indices {
                    workout.exercises[eIdx].sets[sIdx].completed = true
                }
            }
            store.activeWorkout = workout
        }
        store.finishActiveWorkout()
    }

    private func saveTemplateAction() {
        guard let workout = store.activeWorkout else { return }
        store.createTemplate(from: workout)
    }
}

// MARK: - Finish Sheet

struct WorkoutFinishSheet: View {
    let store: WorkoutStore
    var onDiscard: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var saveAsTemplate = false
    @State private var showingDiscardConfirmation = false

    var workout: Workout {
        store.activeWorkout ?? Workout()
    }
    
    var progress: WorkoutLogic.WorkoutProgress {
        WorkoutLogic.calculateProgress(workout: workout)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Title: "Save X of Y sets across A of B exercises"
                VStack(spacing: 10) {
                    Image(systemName: "flag.checkered")
                        .font(.system(size: 40))
                        .foregroundStyle(IronSignalTheme.signalOrange)
                        .padding(.top, 16)
                    
                    Text(progress.finishSheetTitle)
                        .font(.system(size: 22, weight: .heavy))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                    
                    // Small print: unticked sets are not saved
                    Text("Unticked sets are not saved.")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                }
                
                Spacer()

                if progress.completedSets > 0 {
                    Toggle(isOn: $saveAsTemplate) {
                        HStack(spacing: 10) {
                            Image(systemName: "doc.badge.plus")
                                .foregroundStyle(IronSignalTheme.signalOrange)
                            Text("Save routine as template")
                                .font(.system(size: 15, weight: .semibold))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(IronSignalTheme.cardSurface(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                }
                
                // Action Buttons
                VStack(spacing: 12) {
                    // Save and finish (orange, disabled if nothing ticked)
                    Button {
                        if saveAsTemplate {
                            store.createTemplate(from: workout)
                        }
                        store.finishActiveWorkout()
                        dismiss()
                    } label: {
                        Text("Save and finish")
                            .font(.system(size: 18, weight: .heavy))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(progress.completedSets == 0 ? Color.gray.opacity(0.4) : IronSignalTheme.signalOrange)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                    .disabled(progress.completedSets == 0)
                    
                    // Keep going
                    Button {
                        dismiss()
                    } label: {
                        Text("Keep going")
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(IronSignalTheme.secondaryText(for: colorScheme).opacity(0.12))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    
                    // Discard workout (red, triggers bottom action sheet)
                    Button {
                        showingDiscardConfirmation = true
                    } label: {
                        Text("Discard workout")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Color.red)
                            .frame(height: 40)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .navigationTitle("Finish Workout")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.fraction(0.55), .large])
        .confirmationDialog(
            "Discard Workout?",
            isPresented: $showingDiscardConfirmation,
            titleVisibility: .visible
        ) {
            Button("Discard Workout", role: .destructive) {
                store.discardActiveWorkout()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This workout and all recorded sets will be permanently deleted.")
        }
    }
}
