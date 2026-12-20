import SwiftUI

// MARK: - Interactive Anatomical Body Map (MuscleWiki Dual View Architecture)

struct BodyMapView: View {
    @Binding var selectedRegions: Set<MuscleRegion>
    let regionRecovery: [MuscleRegion: RegionRecovery]
    var store: WorkoutStore? = nil
    var onSelectRegion: ((MuscleRegion) -> Void)? = nil
    var onAddExerciseToSession: ((Exercise) -> Void)? = nil

    @State private var inspectedRegion: MuscleRegion? = nil
    @State private var showingExerciseBrowser = false
    @Environment(\.colorScheme) private var colorScheme

    // MuscleWiki Visual Design Specification Constants
    private let canvasBackground = Color(red: 0.063, green: 0.063, blue: 0.063) // #101010
    private let unselectedMuscleFill = Color(red: 0.439, green: 0.427, blue: 0.427) // #706d6d
    private let unselectedMuscleStroke = Color(red: 0.96, green: 0.96, blue: 0.96) // #f5f5f5
    private let selectedMuscleFill = Color(red: 1.0, green: 0.31, blue: 0.482) // #ff4f7b vivid pink
    private let selectedMuscleStroke = Color.white
    private let structuralBodyFill = Color(red: 0.439, green: 0.427, blue: 0.427) // #706d6d
    private let structuralBodyStroke = Color(red: 0.96, green: 0.96, blue: 0.96) // #f5f5f5

    private var activeRegion: MuscleRegion? {
        inspectedRegion ?? selectedRegions.first
    }

    var body: some View {
        VStack(spacing: 12) {
            // 1. Dual View Status & Selection Status Bar
            topControlBar

            // 2. Anatomical Canvas (Solid #101010 dark background, strict viewport clipping)
            anatomicalCanvasView
                .frame(height: 380)
                .background(canvasBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color(white: 0.22), lineWidth: 1)
                )

            // 3. Quick Muscle Group Chips (Fast filter and selection)
            quickMuscleChipsBar

            // 4. Recovery Legend (Separate from anatomy)
            recoveryLegend

            // 5. Selected / Inspected Muscle Details Inspector Card
            if let region = activeRegion {
                inspectedRegionCard(for: region)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showingExerciseBrowser) {
            if let region = activeRegion {
                NavigationStack {
                    MuscleExerciseBrowserSheet(
                        region: region,
                        store: store,
                        onAddExercise: { exercise in
                            onAddExerciseToSession?(exercise)
                            selectedRegions.insert(region)
                        }
                    )
                }
            }
        }
    }

    // MARK: - Top Control Bar

    private var topControlBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))

                Text("DUAL VIEW")
                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
            }

            Spacer()

            // Active Target Counter & Clear Action
            if !selectedRegions.isEmpty {
                HStack(spacing: 6) {
                    Text("\(selectedRegions.count) targeted")
                        .font(.system(size: 11, weight: .heavy, design: .monospaced))
                        .foregroundStyle(selectedMuscleFill)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(selectedMuscleFill.opacity(0.18))
                        .clipShape(Capsule())

                    Button("Clear") {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            selectedRegions.removeAll()
                            inspectedRegion = nil
                        }
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Anatomical Canvas View (Strict Vector Fitting & Hit Testing)

    private var anatomicalCanvasView: some View {
        GeometryReader { geo in
            let size = geo.size
            let viewBox = BodyPathProvider.viewBox(perspective: .both)
            let parts = BodyPathProvider.paths(perspective: .both)

            // Calculate precise aspect-fit scale and centering offsets
            let scale = min(size.width / viewBox.size.width, size.height / viewBox.size.height) * 0.94
            let offsetX = (size.width - viewBox.size.width * scale) / 2.0 - viewBox.origin.x * scale
            let offsetY = (size.height - viewBox.size.height * scale) / 2.0 - viewBox.origin.y * scale

            // Compute paths for rendering and hit testing
            let compiledParts = parts.compactMap { part -> (slug: BodySlug, region: MuscleRegion?, isStructural: Bool, paths: [Path])? in
                let pList = part.allPaths.map {
                    PathBuilder.buildPath(from: $0, scale: scale, offsetX: offsetX, offsetY: offsetY)
                }
                guard !pList.isEmpty else { return nil }
                return (slug: part.slug, region: part.slug.muscleRegion, isStructural: part.slug.isStructuralBodyPart, paths: pList)
            }

            ZStack {
                // High-performance Canvas renderer
                Canvas { context, _ in
                    // Pass 1: Structural body contours (head, hair, neck, hands, feet)
                    for item in compiledParts where item.isStructural {
                        for path in item.paths {
                            context.fill(path, with: .color(structuralBodyFill))
                            context.stroke(path, with: .color(structuralBodyStroke), lineWidth: 1.1)
                        }
                    }

                    // Pass 2: Unselected muscles
                    for item in compiledParts where !item.isStructural {
                        let isSelected = item.region.map { selectedRegions.contains($0) } ?? false
                        if !isSelected {
                            for path in item.paths {
                                context.fill(path, with: .color(unselectedMuscleFill))
                                context.stroke(path, with: .color(unselectedMuscleStroke), lineWidth: 1.1)
                            }
                        }
                    }

                    // Pass 3: Selected muscles (vivid #ff4f7b fill with crisp highlight outline)
                    for item in compiledParts where !item.isStructural {
                        let isSelected = item.region.map { selectedRegions.contains($0) } ?? false
                        if isSelected {
                            for path in item.paths {
                                context.fill(path, with: .color(selectedMuscleFill))
                                context.stroke(path, with: .color(selectedMuscleStroke), lineWidth: 1.5)
                            }
                        }
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    SpatialTapGesture()
                        .onEnded { value in
                            handleTap(at: value.location, compiledParts: compiledParts)
                        }
                )

                // Anatomical orientation labels
                VStack {
                    Spacer()
                    HStack {
                        Text("ANTERIOR")
                            .font(.system(size: 10, weight: .heavy, design: .monospaced))
                            .foregroundStyle(Color.white.opacity(0.40))
                            .frame(maxWidth: .infinity)

                        Text("POSTERIOR")
                            .font(.system(size: 10, weight: .heavy, design: .monospaced))
                            .foregroundStyle(Color.white.opacity(0.40))
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.bottom, 10)
                }
                .allowsHitTesting(false)
            }
        }
        .clipped()
    }

    // MARK: - Tap Detection

    private func handleTap(at point: CGPoint, compiledParts: [(slug: BodySlug, region: MuscleRegion?, isStructural: Bool, paths: [Path])]) {
        // Iterate through interactive muscle regions
        for item in compiledParts where !item.isStructural {
            guard let region = item.region else { continue }
            for path in item.paths {
                if path.contains(point) {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.15)) {
                        toggleRegion(region)
                    }
                    return
                }
            }
        }
    }

    private func toggleRegion(_ region: MuscleRegion) {
        inspectedRegion = region
        if selectedRegions.contains(region) {
            selectedRegions.remove(region)
        } else {
            selectedRegions.insert(region)
        }
        onSelectRegion?(region)
    }

    // MARK: - Quick Muscle Chips Bar

    private var quickMuscleChipsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(MuscleRegion.allCases, id: \.id) { region in
                    let isSelected = selectedRegions.contains(region)
                    let rec = regionRecovery[region]
                    let state = rec?.state ?? .neglected

                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            toggleRegion(region)
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(isSelected ? Color.white : state.color)
                                .frame(width: 6, height: 6)

                            Text(region.displayName)
                                .font(.system(size: 11, weight: .bold))
                        }
                        .padding(.horizontal, 10)
                        .frame(height: 28)
                        .background(isSelected ? selectedMuscleFill : IronSignalTheme.cardSurface(for: colorScheme))
                        .foregroundStyle(isSelected ? Color.white : .primary)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(
                                isSelected ? selectedMuscleFill : IronSignalTheme.cardBorder(for: colorScheme),
                                lineWidth: 1
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
        }
    }

    // MARK: - Recovery State Legend

    private var recoveryLegend: some View {
        HStack(spacing: 8) {
            ForEach(RecoveryState.allCases) { state in
                HStack(spacing: 4) {
                    Circle()
                        .fill(state.color)
                        .frame(width: 8, height: 8)

                    Text(state.displayName)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                }

                if state != RecoveryState.allCases.last {
                    Spacer(minLength: 2)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(IronSignalTheme.cardSurface(for: colorScheme).opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Inspected Region Callout Card

    private func inspectedRegionCard(for region: MuscleRegion) -> some View {
        let recovery = regionRecovery[region]
        let state = recovery?.state ?? .neglected
        let isSelected = selectedRegions.contains(region)

        return VStack(spacing: 10) {
            HStack(spacing: 12) {
                // State icon badge
                ZStack {
                    Circle()
                        .fill(isSelected ? selectedMuscleFill.opacity(0.18) : state.color.opacity(0.18))
                        .frame(width: 40, height: 40)

                    Image(systemName: isSelected ? "checkmark" : state.icon)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(isSelected ? selectedMuscleFill : state.color)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(region.displayName)
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundStyle(.primary)

                        Text(state.displayName)
                            .font(.system(size: 10, weight: .heavy))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(state.color.opacity(0.18))
                            .foregroundStyle(state.color)
                            .clipShape(Capsule())
                    }

                    HStack(spacing: 6) {
                        Text("\(recovery?.readinessPercent ?? 100)% ready")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(.primary)

                        if let hours = recovery?.hoursSinceLastTrained {
                            Text("•")
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            let timeText = hours < 24 ? "\(Int(hours))h ago" : "\(Int(hours / 24))d ago"
                            Text("Trained \(timeText)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        } else {
                            Text("• Never logged")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        }
                    }
                }

                Spacer()

                // Toggle select button
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        toggleRegion(region)
                    }
                } label: {
                    Text(isSelected ? "Remove" : "Target")
                        .font(.system(size: 13, weight: .heavy))
                        .padding(.horizontal, 14)
                        .frame(height: 32)
                        .background(isSelected ? Color.red.opacity(0.15) : selectedMuscleFill)
                        .foregroundStyle(isSelected ? Color.red : Color.white)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            // MuscleWiki-style "Browse Exercises" Shortcut
            Button {
                showingExerciseBrowser = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "list.bullet.rectangle")
                        .font(.system(size: 12, weight: .bold))
                    Text("Browse \(region.displayName) Exercises")
                        .font(.system(size: 12, weight: .bold))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                }
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(colorScheme == .dark ? Color(white: 0.18) : Color(white: 0.90))
                .foregroundStyle(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(IronSignalTheme.cardSurface(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? selectedMuscleFill.opacity(0.6) : IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
        )
    }
}

// MARK: - Muscle Exercise Browser Sheet

struct MuscleExerciseBrowserSheet: View {
    let region: MuscleRegion
    let store: WorkoutStore?
    var onAddExercise: ((Exercise) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var expandedExerciseID: String? = nil

    private var matchingExercises: [Exercise] {
        let all = store?.exercises ?? ExerciseLibraryData.allExercises
        return all.filter { ex in
            guard !ex.archived else { return false }
            let (primary, _) = BodyMapLogic.mapExerciseToRegions(exercise: ex)
            return primary == region
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header summary
                VStack(alignment: .leading, spacing: 4) {
                    Text(region.displayName.uppercased())
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(Color(red: 1.0, green: 0.31, blue: 0.482))

                    Text("\(matchingExercises.count) Available Exercises")
                        .font(.system(size: 22, weight: .heavy))

                    Text("Browse exercises targeting \(region.displayName). Tap any exercise to view execution cues.")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                }
                .padding(.top, 8)

                if matchingExercises.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "dumbbell")
                            .font(.system(size: 32))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        Text("No exercises found for this region.")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(32)
                } else {
                    VStack(spacing: 12) {
                        ForEach(matchingExercises) { exercise in
                            exerciseCard(exercise)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(IronSignalTheme.background(for: colorScheme))
        .navigationTitle(region.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Done") { dismiss() }
            }
        }
    }

    private func exerciseCard(_ exercise: Exercise) -> some View {
        let isExpanded = expandedExerciseID == exercise.id
        let isCompound = BodyMapLogic.isCompound(exercise: exercise)
        let lastSet = store?.lastPerformance(for: exercise.id)

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        // Compound badge
                        Text(isCompound ? "COMPOUND" : "ISOLATION")
                            .font(.system(size: 10, weight: .heavy))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(isCompound ? Color(red: 1.0, green: 0.31, blue: 0.482).opacity(0.18) : IronSignalTheme.coolCyan.opacity(0.18))
                            .foregroundStyle(isCompound ? Color(red: 1.0, green: 0.31, blue: 0.482) : IronSignalTheme.coolCyan)
                            .clipShape(Capsule())

                        // Equipment tag
                        Text(exercise.equipment.capitalized)
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(IronSignalTheme.cardSurface(for: colorScheme))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .clipShape(Capsule())
                    }

                    Text(exercise.name)
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundStyle(.primary)

                    if let last = lastSet, let w = last.weight, let r = last.reps {
                        Text("Last: \(WorkoutLogic.formatWeight(kg: w, unit: store?.weightUnit ?? .kilograms)) × \(r) reps")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(IronSignalTheme.signalGreen)
                    }
                }

                Spacer()

                // Add to session button
                Button {
                    onAddExercise?(exercise)
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .heavy))
                        Text("Add")
                            .font(.system(size: 12, weight: .heavy))
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(Color(red: 1.0, green: 0.31, blue: 0.482))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            // Instructions toggle
            if !exercise.instructions.isEmpty {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        expandedExerciseID = isExpanded ? nil : exercise.id
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(isExpanded ? "Hide instructions" : "Show instructions")
                            .font(.system(size: 12, weight: .bold))
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(Color(red: 1.0, green: 0.31, blue: 0.482))
                }
                .buttonStyle(.plain)

                if isExpanded {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { idx, step in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(idx + 1)")
                                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                                    .frame(width: 18, height: 18)
                                    .background(Color(red: 1.0, green: 0.31, blue: 0.482).opacity(0.18))
                                    .foregroundStyle(Color(red: 1.0, green: 0.31, blue: 0.482))
                                    .clipShape(Circle())

                                Text(step)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            }
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding(14)
        .background(IronSignalTheme.cardSurface(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
        )
    }
}
