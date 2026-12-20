//
//  StrongMeTests.swift
//  StrongMeTests
//
//  Created by Minesh Wadhwa on 26/10/26.
//

import Testing
import Foundation
@testable import StrongMe

struct SetInheritanceTests {

    @Test("new set inherits weight and reps from the first set")
    func newSetInheritsFromFirstSet() throws {
        var exercise = WorkoutExercise(
            exerciseID: "bench-press",
            position: 0,
            sets: [
                LoggedSet(position: 0, kind: .weightReps, weight: 80.0, reps: 10, isUserEdited: true)
            ]
        )

        let addedSet = exercise.addSet(kind: .weightReps)

        #expect(exercise.sets.count == 2)
        #expect(addedSet.weight == 80.0)
        #expect(addedSet.reps == 10)
        #expect(addedSet.isUserEdited == false)
        #expect(exercise.sets[1].weight == 80.0)
        #expect(exercise.sets[1].reps == 10)
        #expect(exercise.sets[1].isUserEdited == false)
    }

    @Test("editing set 1 propagates to untouched sets")
    func editingSet1PropagatesToUntouchedSets() throws {
        var exercise = WorkoutExercise(
            exerciseID: "squat",
            position: 0,
            sets: [
                LoggedSet(position: 0, kind: .weightReps, weight: 60.0, reps: 8, isUserEdited: false),
                LoggedSet(position: 1, kind: .weightReps, weight: 60.0, reps: 8, isUserEdited: false),
                LoggedSet(position: 2, kind: .weightReps, weight: 60.0, reps: 8, isUserEdited: false)
            ]
        )

        // Edit set 1 (index 0)
        exercise.updateSet(at: 0) { set in
            set.weight = 100.0
            set.reps = 5
        }

        #expect(exercise.sets[0].weight == 100.0)
        #expect(exercise.sets[0].reps == 5)
        #expect(exercise.sets[0].isUserEdited == true)

        // Untouched sets 2 and 3 should receive set 1's new values
        #expect(exercise.sets[1].weight == 100.0)
        #expect(exercise.sets[1].reps == 5)
        #expect(exercise.sets[1].isUserEdited == false)

        #expect(exercise.sets[2].weight == 100.0)
        #expect(exercise.sets[2].reps == 5)
        #expect(exercise.sets[2].isUserEdited == false)
    }

    @Test("edited sets are left alone when set 1 is edited")
    func editedSetsAreLeftAlone() throws {
        var exercise = WorkoutExercise(
            exerciseID: "deadlift",
            position: 0,
            sets: [
                LoggedSet(position: 0, kind: .weightReps, weight: 100.0, reps: 5, isUserEdited: false),
                LoggedSet(position: 1, kind: .weightReps, weight: 100.0, reps: 5, isUserEdited: false),
                LoggedSet(position: 2, kind: .weightReps, weight: 100.0, reps: 5, isUserEdited: false)
            ]
        )

        // User edits set 2 directly
        exercise.updateSet(at: 1) { set in
            set.weight = 110.0
            set.reps = 3
        }
        #expect(exercise.sets[1].isUserEdited == true)
        #expect(exercise.sets[1].weight == 110.0)
        #expect(exercise.sets[1].reps == 3)

        // Now user edits set 1
        exercise.updateSet(at: 0) { set in
            set.weight = 120.0
            set.reps = 4
        }

        // Set 1 updated
        #expect(exercise.sets[0].weight == 120.0)
        #expect(exercise.sets[0].reps == 4)

        // Set 2 was previously edited, so it must be LEFT ALONE
        #expect(exercise.sets[1].weight == 110.0)
        #expect(exercise.sets[1].reps == 3)
        #expect(exercise.sets[1].isUserEdited == true)

        // Set 3 was untouched, so it MUST follow Set 1
        #expect(exercise.sets[2].weight == 120.0)
        #expect(exercise.sets[2].reps == 4)
        #expect(exercise.sets[2].isUserEdited == false)
    }

    @Test("updating set 1 by ID propagates to untouched sets")
    func updatingSet1ByIDPropagates() throws {
        let set1 = LoggedSet(position: 0, kind: .weightReps, weight: 50.0, reps: 12)
        let set2 = LoggedSet(position: 1, kind: .weightReps, weight: 50.0, reps: 12)
        var exercise = WorkoutExercise(
            exerciseID: "overhead-press",
            position: 0,
            sets: [set1, set2]
        )

        exercise.updateSet(id: set1.id) { s in
            s.weight = 55.0
            s.reps = 10
        }

        #expect(exercise.sets[0].weight == 55.0)
        #expect(exercise.sets[0].reps == 10)
        #expect(exercise.sets[1].weight == 55.0)
        #expect(exercise.sets[1].reps == 10)
    }
}

struct WorkoutExerciseReorderingTests {

    @Test("reordering exercises rewrites orderIndex and position correctly")
    func reorderingRewritesOrderIndicesCorrectly() throws {
        let ex1 = WorkoutExercise(exerciseID: "bench-press", position: 0, orderIndex: 0)
        let ex2 = WorkoutExercise(exerciseID: "incline-dumbbell-press", position: 1, orderIndex: 1)
        let ex3 = WorkoutExercise(exerciseID: "triceps-pushdown", position: 2, orderIndex: 2)

        var workout = Workout(name: "Push Day")
        workout.exercises = [ex1, ex2, ex3]

        let store = WorkoutStore()
        store.activeWorkout = workout

        // Initial sanity check
        #expect(store.activeWorkout?.exercises.count == 3)
        #expect(store.activeWorkout?.exercises[0].orderIndex == 0)
        #expect(store.activeWorkout?.exercises[1].orderIndex == 1)
        #expect(store.activeWorkout?.exercises[2].orderIndex == 2)

        // Move first item (index 0) to end (destination index 3 in move API)
        store.moveExercise(from: IndexSet(integer: 0), to: 3)

        guard let updatedExercises = store.activeWorkout?.exercises else {
            #expect(Bool(false), "activeWorkout or exercises should exist")
            return
        }

        // Expected new order of IDs: ex2, ex3, ex1
        #expect(updatedExercises.count == 3)
        #expect(updatedExercises[0].id == ex2.id)
        #expect(updatedExercises[1].id == ex3.id)
        #expect(updatedExercises[2].id == ex1.id)

        // Verify orderIndex and position were sequentially rewritten 0, 1, 2
        for (idx, exercise) in updatedExercises.enumerated() {
            #expect(exercise.orderIndex == idx)
            #expect(exercise.position == idx)
        }

        // Now move the last item back up using moveExerciseCard
        store.moveExerciseCard(exerciseID: ex1.id, direction: -1) // from index 2 to index 1
        let swappedOnce = store.activeWorkout!.exercises
        #expect(swappedOnce[1].id == ex1.id)
        #expect(swappedOnce[1].orderIndex == 1)
        #expect(swappedOnce[1].position == 1)

        store.moveExerciseCard(exerciseID: ex1.id, direction: -1) // from index 1 to index 0
        let swappedTwice = store.activeWorkout!.exercises
        #expect(swappedTwice[0].id == ex1.id)
        #expect(swappedTwice[0].orderIndex == 0)
        #expect(swappedTwice[0].position == 0)
        #expect(swappedTwice[1].orderIndex == 1)
        #expect(swappedTwice[2].orderIndex == 2)
    }

    @Test("WorkoutExercise decodes orderIndex with fallback to position")
    func decodesOrderIndexWithFallback() throws {
        let jsonWithoutOrderIndex = """
        {
            "id": "\(UUID().uuidString)",
            "exerciseID": "squat",
            "position": 4,
            "plannedSets": 3,
            "sets": []
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(WorkoutExercise.self, from: jsonWithoutOrderIndex)
        #expect(decoded.position == 4)
        #expect(decoded.orderIndex == 4)
    }
}

struct SupersetTests {

    @Test("linking two adjacent exercises assigns the same supersetGroupID")
    func linkingAdjacentExercises() throws {
        let ex1 = WorkoutExercise(exerciseID: "bench-press", position: 0)
        let ex2 = WorkoutExercise(exerciseID: "barbell-row", position: 1)
        let ex3 = WorkoutExercise(exerciseID: "lateral-raise", position: 2)

        var workout = Workout(name: "Upper")
        workout.exercises = [ex1, ex2, ex3]

        let store = WorkoutStore()
        store.activeWorkout = workout

        #expect(store.activeWorkout?.exercises[0].supersetGroupID == nil)
        #expect(store.activeWorkout?.exercises[1].supersetGroupID == nil)

        // Link ex1 and ex2 (indices 0 and 1)
        store.toggleLinkBetween(upperIndex: 0, lowerIndex: 1)

        let exercises = store.activeWorkout!.exercises
        #expect(exercises[0].supersetGroupID != nil)
        #expect(exercises[1].supersetGroupID != nil)
        #expect(exercises[0].supersetGroupID == exercises[1].supersetGroupID)
        #expect(exercises[2].supersetGroupID == nil)
    }

    @Test("unlinking linked exercises clears their supersetGroupID")
    func unlinkingLinkedExercises() throws {
        let groupID = UUID()
        let ex1 = WorkoutExercise(exerciseID: "bench-press", position: 0, supersetGroupID: groupID)
        let ex2 = WorkoutExercise(exerciseID: "barbell-row", position: 1, supersetGroupID: groupID)
        let ex3 = WorkoutExercise(exerciseID: "lateral-raise", position: 2)

        var workout = Workout(name: "Upper")
        workout.exercises = [ex1, ex2, ex3]

        let store = WorkoutStore()
        store.activeWorkout = workout

        // Unlink ex1 and ex2
        store.toggleLinkBetween(upperIndex: 0, lowerIndex: 1)

        let exercises = store.activeWorkout!.exercises
        #expect(exercises[0].supersetGroupID == nil)
        #expect(exercises[1].supersetGroupID == nil)
        #expect(exercises[2].supersetGroupID == nil)
    }

    @Test("reordering moves the entire superset group together atomically")
    func reorderingMovesEntireSupersetGroup() throws {
        let groupID = UUID()
        let ex1 = WorkoutExercise(exerciseID: "bench-press", position: 0, supersetGroupID: groupID)
        let ex2 = WorkoutExercise(exerciseID: "barbell-row", position: 1, supersetGroupID: groupID)
        let ex3 = WorkoutExercise(exerciseID: "squat", position: 2)
        let ex4 = WorkoutExercise(exerciseID: "leg-press", position: 3)

        var workout = Workout(name: "Full Body")
        workout.exercises = [ex1, ex2, ex3, ex4]

        let store = WorkoutStore()
        store.activeWorkout = workout

        // Move superset group (bench-press + barbell-row) to the end (destination 4)
        store.moveSupersetGroup(groupID: groupID, to: 4)

        let reordered = store.activeWorkout!.exercises
        #expect(reordered.count == 4)

        // First two should now be ex3 and ex4
        #expect(reordered[0].id == ex3.id)
        #expect(reordered[1].id == ex4.id)

        // Last two should be the intact superset group
        #expect(reordered[2].id == ex1.id)
        #expect(reordered[3].id == ex2.id)
        #expect(reordered[2].supersetGroupID == groupID)
        #expect(reordered[3].supersetGroupID == groupID)

        // All orderIndex and position values should be sequentially 0, 1, 2, 3
        for (idx, ex) in reordered.enumerated() {
            #expect(ex.orderIndex == idx)
            #expect(ex.position == idx)
        }
    }
}

// MARK: - Suggested Workout & Last-Hit Tests

struct SuggestedWorkoutTests {

    let sampleExercises: [Exercise] = [
        Exercise(id: "bench-press", name: "Barbell Bench Press", muscleGroup: "Chest", equipment: "Barbell", kind: .weightReps),
        Exercise(id: "incline-db-press", name: "Incline Dumbbell Press", muscleGroup: "Chest", equipment: "Dumbbell", kind: .weightReps),
        Exercise(id: "triceps-pushdown", name: "Triceps Pushdown", muscleGroup: "Triceps", equipment: "Cable", kind: .weightReps),
        Exercise(id: "barbell-squat", name: "Barbell Squat", muscleGroup: "Quads", equipment: "Barbell", kind: .weightReps),
        Exercise(id: "leg-press", name: "Leg Press", muscleGroup: "Quads", equipment: "Machine", kind: .weightReps),
        Exercise(id: "pull-up", name: "Pull Up", muscleGroup: "Back", equipment: "Bodyweight", kind: .weightReps),
        Exercise(id: "barbell-row", name: "Barbell Row", muscleGroup: "Back", equipment: "Barbell", kind: .weightReps),
        Exercise(id: "bicep-curl", name: "Bicep Curl", muscleGroup: "Biceps", equipment: "Dumbbell", kind: .weightReps)
    ]

    @Test("last-hit date calculation and formatted strings")
    func lastHitCalculationAndFormatting() throws {
        let now = Date(timeIntervalSince1970: 1_700_000_000) // Fixed point in time
        let calendar = Calendar.current

        let dateToday = now
        let dateYesterday = calendar.date(byAdding: .day, value: -1, to: now)!
        let dateSixDaysAgo = calendar.date(byAdding: .day, value: -6, to: now)!

        #expect(WorkoutLogic.formatLastTrained(date: dateToday, now: now) == "Today")
        #expect(WorkoutLogic.formatLastTrained(date: dateYesterday, now: now) == "1 day ago")
        #expect(WorkoutLogic.formatLastTrained(date: dateSixDaysAgo, now: now) == "6 days ago")
        #expect(WorkoutLogic.formatLastTrained(date: nil, now: now) == "Never logged")

        // Workouts history
        var workout1 = Workout(name: "Leg Day")
        workout1.startedAt = dateYesterday
        workout1.exercises = [WorkoutExercise(exerciseID: "barbell-squat", position: 0)]

        var workout2 = Workout(name: "Chest Day")
        workout2.startedAt = dateSixDaysAgo
        workout2.exercises = [WorkoutExercise(exerciseID: "bench-press", position: 0)]

        let history = [workout1, workout2]

        let chestDate = WorkoutLogic.lastTrainedDate(for: "Chest", in: history, exercises: sampleExercises)
        #expect(chestDate == dateSixDaysAgo)

        let quadsDate = WorkoutLogic.lastTrainedDate(for: "Quads", in: history, exercises: sampleExercises)
        #expect(quadsDate == dateYesterday)

        let backDate = WorkoutLogic.lastTrainedDate(for: "Back", in: history, exercises: sampleExercises)
        #expect(backDate == nil)

        let tag = WorkoutLogic.lastTrainedTag(for: "Chest", in: history, exercises: sampleExercises, now: now)
        #expect(tag == "Chest: 6 days ago")
    }

    @Test("selection logic: session two back minus most recent")
    func sessionTwoBackMinusMostRecentSelection() throws {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let calendar = Calendar.current

        // User's templates
        var pushTemplate = WorkoutTemplate(name: "Push Routine")
        pushTemplate.exercises = [
            WorkoutExercise(exerciseID: "bench-press", position: 0, plannedSets: 3),
            WorkoutExercise(exerciseID: "triceps-pushdown", position: 1, plannedSets: 3)
        ]

        var pullTemplate = WorkoutTemplate(name: "Pull Routine")
        pullTemplate.exercises = [
            WorkoutExercise(exerciseID: "pull-up", position: 0, plannedSets: 3),
            WorkoutExercise(exerciseID: "bicep-curl", position: 1, plannedSets: 3)
        ]

        var legTemplate = WorkoutTemplate(name: "Leg Routine")
        legTemplate.exercises = [
            WorkoutExercise(exerciseID: "barbell-squat", position: 0, plannedSets: 4)
        ]

        let userTemplates = [pushTemplate, pullTemplate, legTemplate]

        // Most recent workout (session 0): Trained Quads and Triceps
        var recentSession = Workout(name: "Recent Session")
        recentSession.startedAt = calendar.date(byAdding: .day, value: -1, to: now)!
        recentSession.exercises = [
            WorkoutExercise(exerciseID: "barbell-squat", position: 0), // Quads
            WorkoutExercise(exerciseID: "triceps-pushdown", position: 1) // Triceps
        ]

        // Session two back (session 1): Trained Chest and Triceps
        var twoBackSession = Workout(name: "Two-Back Session")
        twoBackSession.startedAt = calendar.date(byAdding: .day, value: -4, to: now)!
        twoBackSession.exercises = [
            WorkoutExercise(exerciseID: "bench-press", position: 0), // Chest
            WorkoutExercise(exerciseID: "triceps-pushdown", position: 1) // Triceps
        ]

        let workouts = [recentSession, twoBackSession]

        let suggested = WorkoutLogic.generateSuggestedWorkout(
            workouts: workouts,
            templates: userTemplates,
            exercises: sampleExercises,
            now: now
        )

        #expect(suggested != nil)
        guard let suggestion = suggested else { return }

        // Triceps was in session two back BUT also trained in most recent session,
        // so Triceps must be removed.
        // Remaining muscle group from session two back is Chest.
        // Longest untrained is Back (Never logged).
        #expect(suggestion.targetMuscleGroups.contains("Chest"))
        #expect(!suggestion.targetMuscleGroups.contains("Triceps"))

        // Selected exercises must come ONLY from user templates
        let templateExerciseIDs = Set(userTemplates.flatMap { $0.exercises.map(\.exerciseID) })
        for item in suggestion.exercises {
            #expect(templateExerciseIDs.contains(item.exerciseID))
        }

        // Must include template exercises targeting Chest
        let chestExercises = suggestion.exercises.filter { item in
            sampleExercises.first(where: { $0.id == item.exerciseID })?.muscleGroup == "Chest"
        }
        #expect(!chestExercises.isEmpty)
    }

    @Test("suggests template exercise targeting longest untrained muscle group")
    func longestUntrainedMuscleGroupSuggestion() throws {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let calendar = Calendar.current

        var pullTemplate = WorkoutTemplate(name: "Back & Biceps")
        pullTemplate.exercises = [
            WorkoutExercise(exerciseID: "pull-up", position: 0, plannedSets: 4),
            WorkoutExercise(exerciseID: "bicep-curl", position: 1, plannedSets: 3)
        ]

        var pushTemplate = WorkoutTemplate(name: "Chest & Triceps")
        pushTemplate.exercises = [
            WorkoutExercise(exerciseID: "bench-press", position: 0, plannedSets: 3)
        ]

        let userTemplates = [pullTemplate, pushTemplate]

        // History: Chest was trained 3 days ago, Back has never been logged
        var chestWorkout = Workout(name: "Chest Day")
        chestWorkout.startedAt = calendar.date(byAdding: .day, value: -3, to: now)!
        chestWorkout.exercises = [WorkoutExercise(exerciseID: "bench-press", position: 0)]

        var secondWorkout = Workout(name: "Chest Day 2")
        secondWorkout.startedAt = calendar.date(byAdding: .day, value: -6, to: now)!
        secondWorkout.exercises = [WorkoutExercise(exerciseID: "bench-press", position: 0)]

        let workouts = [chestWorkout, secondWorkout]

        let suggested = WorkoutLogic.generateSuggestedWorkout(
            workouts: workouts,
            templates: userTemplates,
            exercises: sampleExercises,
            now: now
        )

        #expect(suggested != nil)
        guard let suggestion = suggested else { return }

        // Back is the longest untrained (never logged)
        #expect(suggestion.longestUntrainedMuscleGroup == "Back")

        // An exercise targeting Back must be suggested and flagged as isUntrainedLongest
        let untrainedLongestItem = suggestion.exercises.first(where: { $0.isUntrainedLongest })
        #expect(untrainedLongestItem != nil)
        #expect(untrainedLongestItem?.exerciseID == "pull-up")
    }

    @Test("constraints: exercises come ONLY from user templates; returns nil if no templates")
    func exercisesStrictlyFromUserTemplates() throws {
        let now = Date()

        // 1. If user has no templates, return nil
        let noTemplates = WorkoutLogic.generateSuggestedWorkout(
            workouts: [],
            templates: [],
            exercises: sampleExercises,
            now: now
        )
        #expect(noTemplates == nil)

        // 2. User has only 1 template with 1 exercise
        var singleTemplate = WorkoutTemplate(name: "Minimal Routine")
        singleTemplate.exercises = [WorkoutExercise(exerciseID: "bench-press", position: 0, plannedSets: 3)]

        let suggestion = WorkoutLogic.generateSuggestedWorkout(
            workouts: [],
            templates: [singleTemplate],
            exercises: sampleExercises,
            now: now
        )

        #expect(suggestion != nil)
        #expect(suggestion?.exercises.count == 1)
        #expect(suggestion?.exercises[0].exerciseID == "bench-press")
        #expect(suggestion?.exercises[0].sourceTemplateName == "Minimal Routine")
    }
}

struct DefaultRoutinesTests {

    @Test("defaultTemplates builds 7 comprehensive routines with 6 exercises each")
    func defaultTemplatesAreComprehensive() throws {
        let exercises = WorkoutStore.defaultExercises
        let templates = WorkoutStore.defaultTemplates(for: exercises)

        #expect(templates.count == 7)
        for template in templates {
            #expect(template.exercises.count == 6)
            #expect(!(template.notes ?? "").isEmpty)
        }
    }

    @Test("mergeDefaultTemplates upgrades untouched legacy defaults while keeping custom routines")
    func mergeDefaultTemplatesUpgradesLegacy() throws {
        let exercises = WorkoutStore.defaultExercises
        let legacyPush = WorkoutTemplate(
            name: "Push Day - Chest & Triceps",
            exercises: [WorkoutExercise(exerciseID: "bench-press-barbell", position: 0, plannedSets: 3)]
        )
        let custom = WorkoutTemplate(
            name: "My Custom Split",
            exercises: [WorkoutExercise(exerciseID: "pull-up", position: 0, plannedSets: 4)]
        )

        let merged = WorkoutStore.mergeDefaultTemplates(existing: [legacyPush, custom], for: exercises)
        #expect(merged.count == 8)
        #expect(merged.contains(where: { $0.name == "My Custom Split" }))
        #expect(merged.first(where: { $0.name.hasPrefix("Push Day") })?.exercises.count == 6)
    }
}


