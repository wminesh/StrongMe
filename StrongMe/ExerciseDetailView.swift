import SwiftUI
import Charts

// MARK: - Exercise Detail Screen (4 Tabs: About, History, Charts, Records)

struct ExerciseDetailView: View {
    @Bindable var store: WorkoutStore
    let exerciseID: String
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTab: DetailTab = .about
    @State private var showingEditSheet = false
    @State private var showingDuplicateSuccess = false
    @State private var showingDeleteConfirmation = false
    
    enum DetailTab: String, CaseIterable, Identifiable {
        case about = "About"
        case history = "History"
        case charts = "Charts"
        case records = "Records"
        var id: String { rawValue }
    }
    
    var exercise: Exercise? {
        store.exercise(for: exerciseID)
    }
    
    var effectiveUnit: WeightUnit {
        store.weightUnit
    }

    var body: some View {
        Group {
            if let exercise {
                VStack(spacing: 0) {
                    // Custom segmented tab picker
                    tabSelector
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(IronSignalTheme.background(for: colorScheme))
                    
                    Divider()
                    
                    // Tab content
                    TabView(selection: $selectedTab) {
                        AboutTabView(store: store, exercise: exercise)
                            .tag(DetailTab.about)
                        
                        HistoryTabView(store: store, exercise: exercise)
                            .tag(DetailTab.history)
                        
                        ChartsTabView(store: store, exercise: exercise)
                            .tag(DetailTab.charts)
                        
                        RecordsTabView(store: store, exercise: exercise)
                            .tag(DetailTab.records)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
                .navigationTitle(exercise.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            if exercise.isCustom {
                                Button {
                                    showingEditSheet = true
                                } label: {
                                    Label("Edit Exercise", systemImage: "pencil")
                                }
                                
                                Button(role: .destructive) {
                                    store.archiveExercise(exercise.id)
                                    dismiss()
                                } label: {
                                    Label("Archive Exercise", systemImage: "archivebox")
                                }
                            } else {
                                Button {
                                    _ = store.duplicateAsCustomExercise(exercise)
                                    showingDuplicateSuccess = true
                                } label: {
                                    Label("Duplicate as Custom", systemImage: "doc.on.doc")
                                }
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
                .sheet(isPresented: $showingEditSheet) {
                    if let ex = store.exercise(for: exerciseID) {
                        NavigationStack {
                            EditCustomExerciseView(store: store, exercise: ex)
                        }
                    }
                }
                .alert("Duplicated", isPresented: $showingDuplicateSuccess) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text("Exercise duplicated as an editable custom exercise.")
                }
                .confirmationDialog(
                    "Permanently Delete \(exercise.name)?",
                    isPresented: $showingDeleteConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Permanently Delete", role: .destructive) {
                        store.permanentlyDeleteExercise(exercise.id)
                        dismiss()
                    }
                    Button("Cancel", role: .cancel) { }
                } message: {
                    Text("This will permanently remove \"\(exercise.name)\" from your library. This cannot be undone.")
                }
            } else {
                ContentUnavailableView("Exercise Not Found", systemImage: "exclamationmark.triangle")
            }
        }
        .background(IronSignalTheme.background(for: colorScheme))
    }
    
    // MARK: - Segmented Header
    private var tabSelector: some View {
        HStack(spacing: 6) {
            ForEach(DetailTab.allCases) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.system(size: 14, weight: selectedTab == tab ? .heavy : .medium))
                        .foregroundStyle(selectedTab == tab ? IronSignalTheme.signalOrange : IronSignalTheme.secondaryText(for: colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            selectedTab == tab
                                ? IronSignalTheme.cardSurface(for: colorScheme)
                                : Color.clear
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(
                                    selectedTab == tab ? IronSignalTheme.signalOrange.opacity(0.3) : Color.clear,
                                    lineWidth: 1
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(IronSignalTheme.cardSurface(for: colorScheme).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - 1. About Tab View

struct AboutTabView: View {
    let store: WorkoutStore
    let exercise: Exercise
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header badge row
                HStack(spacing: 8) {
                    let lastHit = store.lastTrainedDescription(for: exercise.muscleGroup)
                    BadgePill(title: "\(exercise.muscleGroup): \(lastHit)", color: IronSignalTheme.signalOrange)
                    BadgePill(title: exercise.equipment, color: IronSignalTheme.coolCyan)
                    BadgePill(title: exercise.kind.rawValue, color: Color.gray)
                    if exercise.isCustom {
                        BadgePill(title: "Custom", color: IronSignalTheme.recordGold)
                    }
                    Spacer()
                }

                // Exercise Diagram Image if available
                if let imagePath = exercise.imageAsset, imagePath.hasPrefix("http"), let url = URL(string: imagePath) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 220)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
                                )
                        case .failure(_), .empty:
                            EmptyView()
                        @unknown default:
                            EmptyView()
                        }
                    }
                }
                
                // Instructions Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("INSTRUCTIONS")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                    
                    if exercise.instructions.isEmpty {
                        Text("No step-by-step instructions available for this exercise.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { index, step in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                                        .foregroundStyle(IronSignalTheme.signalOrange)
                                        .frame(width: 24, height: 24)
                                        .background(IronSignalTheme.signalOrange.opacity(0.15))
                                        .clipShape(Circle())
                                    
                                    Text(step)
                                        .font(.system(size: 15))
                                        .foregroundStyle(.primary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding(16)
                        .background(IronSignalTheme.cardSurface(for: colorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                
                // Muscles Worked
                VStack(alignment: .leading, spacing: 10) {
                    Text("MUSCLES TARGETED")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Primary:")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.primary)
                            let lastHit = store.lastTrainedDescription(for: exercise.muscleGroup)
                            Text("\(exercise.muscleGroup) (\(lastHit))")
                                .font(.system(size: 14))
                                .foregroundStyle(IronSignalTheme.signalOrange)
                        }
                        
                        if !exercise.secondaryMuscles.isEmpty {
                            HStack(alignment: .top) {
                                Text("Secondary:")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(.primary)
                                Text(exercise.secondaryMuscles.joined(separator: ", "))
                                    .font(.system(size: 14))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(IronSignalTheme.cardSurface(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                // Aliases if any
                if !exercise.aliases.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ALSO KNOWN AS")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        
                        Text(exercise.aliases.joined(separator: ", "))
                            .font(.subheadline)
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(IronSignalTheme.cardSurface(for: colorScheme))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(16)
        }
    }
}

// MARK: - 2. History Tab View

struct HistoryTabView: View {
    let store: WorkoutStore
    let exercise: Exercise
    @Environment(\.colorScheme) private var colorScheme

    var historySessions: [WorkoutLogic.ExerciseSessionHistory] {
        WorkoutLogic.exerciseHistory(for: exercise.id, in: store.workouts, defaultUnit: store.weightUnit)
    }

    var body: some View {
        Group {
            if historySessions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("No History Yet")
                        .font(.headline)
                    Text("Complete a session with \(exercise.name) to track your sets and weights here.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(historySessions) { session in
                        Section(header: Text("\(session.workoutName) • \(session.date.formatted(date: .abbreviated, time: .omitted))")) {
                            ForEach(Array(session.completedSets.enumerated()), id: \.element.id) { idx, set in
                                HStack {
                                    Text("\(idx + 1)")
                                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                        .frame(width: 24, alignment: .leading)
                                    
                                    if let w = set.weight, w > 0 {
                                        Text(WorkoutLogic.formatWeight(kg: w, unit: session.cardUnit))
                                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                                    }
                                    
                                    if let r = set.reps, r > 0 {
                                        Text("× \(r) reps")
                                            .font(.system(size: 14))
                                    }
                                    
                                    if let d = set.distance, d > 0 {
                                        Text(String(format: "%.2f km", d))
                                            .font(.system(size: 14))
                                    }
                                    
                                    if let dur = set.duration, dur > 0 {
                                        Text("\(dur)s")
                                            .font(.system(size: 14))
                                    }
                                    
                                    Spacer()
                                    
                                    // 1RM indicator if applicable
                                    if let w = set.weight, let r = set.reps, w > 0, r > 0 {
                                        let est1RM = WorkoutLogic.calculate1RM(weightKg: w, reps: r)
                                        Text("1RM: \(WorkoutLogic.formatWeight(kg: est1RM, unit: session.cardUnit))")
                                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
    }
}

// MARK: - 3. Charts Tab View

struct ChartsTabView: View {
    let store: WorkoutStore
    let exercise: Exercise
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedMetric: Metric = .estimated1RM
    
    enum Metric: String, CaseIterable, Identifiable {
        case estimated1RM = "1RM"
        case maxWeight = "Max Weight"
        case totalVolume = "Volume"
        var id: String { rawValue }
    }

    var historySessions: [WorkoutLogic.ExerciseSessionHistory] {
        WorkoutLogic.exerciseHistory(for: exercise.id, in: store.workouts, defaultUnit: store.weightUnit)
            .sorted { $0.date < $1.date } // Chronological for charts
    }

    var chartData: [(date: Date, value: Double)] {
        historySessions.compactMap { session in
            let val: Double
            switch selectedMetric {
            case .estimated1RM:
                val = session.max1RMKg * store.weightUnit.multiplier
            case .maxWeight:
                val = session.maxWeightKg * store.weightUnit.multiplier
            case .totalVolume:
                val = session.totalVolumeKg * store.weightUnit.multiplier
            }
            return val > 0 ? (session.date, val) : nil
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            // Metric Picker
            Picker("Metric", selection: $selectedMetric) {
                ForEach(Metric.allCases) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 12)

            if chartData.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.xyaxis.line")
                        .font(.system(size: 44))
                        .foregroundStyle(.secondary)
                    Text("No Chart Data Available")
                        .font(.headline)
                    Text("Log at least one completed set with weight and reps to visualize progress.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(selectedMetric.rawValue.uppercased())
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        
                        Text("(\(store.weightUnit.rawValue))")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        
                        Spacer()
                        
                        if let lastVal = chartData.last?.value {
                            Text(String(format: "%.1f %@", lastVal, store.weightUnit.rawValue))
                                .font(.system(size: 15, weight: .heavy, design: .monospaced))
                                .foregroundStyle(IronSignalTheme.signalOrange)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Chart {
                        ForEach(chartData, id: \.date) { item in
                            LineMark(
                                x: .value("Date", item.date),
                                y: .value("Value", item.value)
                            )
                            .foregroundStyle(IronSignalTheme.signalOrange)
                            .interpolationMethod(.monotone)
                            
                            PointMark(
                                x: .value("Date", item.date),
                                y: .value("Value", item.value)
                            )
                            .foregroundStyle(IronSignalTheme.coolCyan)
                            .symbolSize(40)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                    .frame(height: 260)
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 16)
                .background(IronSignalTheme.cardSurface(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 16)
                
                Spacer()
            }
        }
    }
}

// MARK: - 4. Records Tab View

struct RecordsTabView: View {
    let store: WorkoutStore
    let exercise: Exercise
    @Environment(\.colorScheme) private var colorScheme

    var prs: WorkoutLogic.ExercisePersonalRecords {
        WorkoutLogic.personalRecords(for: exercise.id, in: store.workouts)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("ALL-TIME PERSONAL BESTS")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    prCard(
                        title: "HEAVIEST WEIGHT",
                        value: prs.maxWeightKg > 0 ? WorkoutLogic.formatWeight(kg: prs.maxWeightKg, unit: store.weightUnit) : "—",
                        subtitle: prs.maxWeightReps > 0 ? "for \(prs.maxWeightReps) reps" : nil,
                        date: prs.maxWeightDate,
                        color: IronSignalTheme.signalOrange
                    )

                    prCard(
                        title: "ESTIMATED 1RM",
                        value: prs.max1RMKg > 0 ? WorkoutLogic.formatWeight(kg: prs.max1RMKg, unit: store.weightUnit) : "—",
                        subtitle: "Epley Formula",
                        date: prs.max1RMDate,
                        color: IronSignalTheme.recordGold
                    )

                    prCard(
                        title: "BEST SESSION VOLUME",
                        value: prs.maxVolumeKg > 0 ? WorkoutLogic.formatWeight(kg: prs.maxVolumeKg, unit: store.weightUnit) : "—",
                        subtitle: "Total weight lifted",
                        date: prs.maxVolumeDate,
                        color: IronSignalTheme.coolCyan
                    )

                    prCard(
                        title: "MAX REPS",
                        value: prs.maxReps > 0 ? "\(prs.maxReps)" : "—",
                        subtitle: prs.maxRepsWeightKg > 0 ? "@ \(WorkoutLogic.formatWeight(kg: prs.maxRepsWeightKg, unit: store.weightUnit))" : nil,
                        date: prs.maxRepsDate,
                        color: IronSignalTheme.signalGreen
                    )
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func prCard(title: String, value: String, subtitle: String?, date: Date?, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 10, weight: .heavy))
                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
            
            Text(value)
                .font(.system(size: 20, weight: .heavy, design: .monospaced))
                .foregroundStyle(color)
            
            if let subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            if let date {
                Text(date.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                    .padding(.top, 2)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IronSignalTheme.cardSurface(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Reusable UI Components

struct BadgePill: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title)
            .font(.system(size: 11, weight: .heavy))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

// MARK: - Edit Custom Exercise View

struct EditCustomExerciseView: View {
    let store: WorkoutStore
    @State var exercise: Exercise
    @Environment(\.dismiss) private var dismiss

    let muscleGroups = ["Abs", "Back", "Biceps", "Calves", "Chest", "Forearms", "Glutes", "Hamstrings", "Quads", "Shoulders", "Triceps", "Cardio", "Full Body", "Other"]
    let equipments = ["Barbell", "Dumbbell", "Cable", "Machine", "Bodyweight", "Kettlebell", "None", "Other"]

    var body: some View {
        Form {
            Section("Details") {
                TextField("Name", text: $exercise.name)
                
                Picker("Muscle Group", selection: $exercise.muscleGroup) {
                    ForEach(muscleGroups, id: \.self) { Text($0).tag($0) }
                }
                
                Picker("Equipment", selection: $exercise.equipment) {
                    ForEach(equipments, id: \.self) { Text($0).tag($0) }
                }
                
                Picker("Exercise Type", selection: $exercise.kind) {
                    ForEach(ExerciseKind.allCases) { kind in
                        Text(kind.rawValue).tag(kind)
                    }
                }
            }
        }
        .navigationTitle("Edit Exercise")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    store.updateCustomExercise(exercise)
                    dismiss()
                }
                .disabled(exercise.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}
