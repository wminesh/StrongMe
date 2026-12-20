import Foundation

/// Master registry providing 300+ comprehensive exercises covering all 10 Muscle Groups and 9 Equipment categories
enum ExerciseLibraryData {
    static let allExercises: [Exercise] = {
        var list: [Exercise] = []
        var seen = Set<String>()
        
        // 1. Mandatory detailed seed exercises from Section 4
        for ex in seedMandatory {
            if !seen.contains(ex.name.lowercased()) {
                seen.insert(ex.name.lowercased())
                list.append(ex)
            }
        }
        
        // 2. Comprehensive catalog definitions across all muscle groups
        for (name, muscle, eq, kind, aliases) in masterCatalog {
            let key = name.lowercased()
            if !seen.contains(key) {
                seen.insert(key)
                let slug = key.replacingOccurrences(of: " ", with: "-")
                    .replacingOccurrences(of: "(", with: "")
                    .replacingOccurrences(of: ")", with: "")
                    .replacingOccurrences(of: "/", with: "-")
                    .replacingOccurrences(of: ",", with: "")
                list.append(
                    Exercise(
                        id: slug,
                        name: name,
                        aliases: aliases,
                        muscleGroup: muscle,
                        secondaryMuscles: [],
                        equipment: eq,
                        category: eq,
                        kind: kind,
                        instructions: catalogInstructions[name] ?? [
                            "Set up with proper posture and adjust \(eq.lowercased()) resistance.",
                            "Engage your \(muscle.lowercased()) muscles and initiate the movement with control.",
                            "Hold peak contraction for a brief pause.",
                            "Return smoothly to the starting position through a full range of motion."
                        ]
                    )
                )
            }
        }
        
        return list.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }()

    // MARK: - Section 4: Mandatory Exercises
    private static let seedMandatory: [Exercise] = [
        Exercise(
            id: "ab-wheel",
            name: "Ab Wheel",
            aliases: ["ab roller", "wheel rollout"],
            muscleGroup: "Abs",
            secondaryMuscles: ["Lats", "Shoulders"],
            equipment: "Other",
            category: "Other",
            kind: .weightReps,
            instructions: [
                "Kneel on the floor with your knees hip-width apart and grip the ab wheel handles directly beneath your shoulders.",
                "Engage your core, tuck your pelvis slightly, and slowly roll the wheel forward in a straight line.",
                "Extend as far as you can while maintaining a flat, neutral spine without arching your lower back.",
                "Contract your abdominal muscles to pull the wheel back towards your knees to return to the starting position."
            ]
        ),
        Exercise(
            id: "aerobics",
            name: "Aerobics",
            aliases: ["cardio aerobics", "step aerobics", "dance cardio"],
            muscleGroup: "Cardio",
            secondaryMuscles: ["Calves", "Quads", "Glutes"],
            equipment: "None",
            category: "Cardio",
            kind: .duration,
            instructions: [
                "Begin with a brisk dynamic warm-up to elevate your heart rate and loosen major joints.",
                "Perform rhythmic, high-energy aerobic movements such as high knees, jumping jacks, and side steps.",
                "Maintain steady breathing and keep your core gently braced throughout each movement combo.",
                "Cool down with light walking and gentle full-body stretches at the conclusion of the session."
            ]
        ),
        Exercise(
            id: "arnold-press-dumbbell",
            name: "Arnold Press (Dumbbell)",
            aliases: ["dumbbell arnold press", "rotating shoulder press"],
            muscleGroup: "Shoulders",
            secondaryMuscles: ["Triceps", "Upper Chest"],
            equipment: "Dumbbell",
            category: "Dumbbell",
            kind: .weightReps,
            instructions: [
                "Sit on an upright bench holding a pair of dumbbells at shoulder height with palms facing your chest.",
                "Press the weights overhead while rotating your wrists outward so your palms face forward at the top.",
                "Lock out your elbows softly at the peak without overarching your lumbar spine.",
                "Reverse the motion under control, rotating your palms back toward your chest as you lower the weights."
            ]
        ),
        Exercise(
            id: "around-the-world",
            name: "Around the World",
            aliases: ["around the worlds dumbbell", "circular chest flye"],
            muscleGroup: "Chest",
            secondaryMuscles: ["Shoulders", "Biceps"],
            equipment: "Dumbbell",
            category: "Dumbbell",
            kind: .weightReps,
            instructions: [
                "Lie flat on a workout bench holding dumbbells at your thighs with palms facing upward.",
                "Keep a slight bend in your elbows and swing both dumbbells out to your sides in a wide circular arc.",
                "Continue the arc overhead until the dumbbells almost meet above your head.",
                "Trace the exact same circular path back down to your thighs under complete control."
            ]
        ),
        Exercise(
            id: "back-extension",
            name: "Back Extension",
            aliases: ["hyperextension", "lower back extension", "45 degree extension"],
            muscleGroup: "Back",
            secondaryMuscles: ["Glutes", "Hamstrings"],
            equipment: "Bodyweight",
            category: "Bodyweight",
            kind: .weightReps,
            instructions: [
                "Position yourself face down on a hyperextension bench with hips resting on the pad and ankles secured.",
                "Cross your arms over your chest or hold a weight plate against your upper torso.",
                "Bend forward at the waist under control, lowering your upper body toward the floor.",
                "Raise your torso until your body forms a straight line, squeezing your lower back and glutes at the top."
            ]
        ),
        Exercise(
            id: "back-extension-machine",
            name: "Back Extension (Machine)",
            aliases: ["seated back extension", "machine back extension"],
            muscleGroup: "Back",
            secondaryMuscles: ["Glutes"],
            equipment: "Machine",
            category: "Machine",
            kind: .weightReps,
            instructions: [
                "Sit on the machine with your feet flat on the footrests and the upper back pad comfortably against your shoulder blades.",
                "Secure the lap belt if available and grasp the side handles for stability.",
                "Extend your spine backward against the resistance pad in a smooth, controlled motion.",
                "Pause briefly at peak extension, then slowly return to the upright starting position."
            ]
        ),
        Exercise(
            id: "ball-slams",
            name: "Ball Slams",
            aliases: ["medicine ball slam", "slam ball"],
            muscleGroup: "Full Body",
            secondaryMuscles: ["Abs", "Shoulders", "Lats"],
            equipment: "Other",
            category: "Other",
            kind: .weightReps,
            instructions: [
                "Stand tall with feet shoulder-width apart, holding a non-bouncing slam ball in both hands.",
                "Lift the ball overhead with full hip extension and rising slightly onto the balls of your feet.",
                "Vigorously slam the ball into the floor between your feet by flexing your hips and snapping your core.",
                "Squat down to catch the ball on the rebound or scoop it off the floor, immediately transitioning into the next rep."
            ]
        ),
        Exercise(
            id: "battle-ropes",
            name: "Battle Ropes",
            aliases: ["rope waves", "battle rope slams", "alternating waves"],
            muscleGroup: "Cardio",
            secondaryMuscles: ["Shoulders", "Forearms", "Core"],
            equipment: "Other",
            category: "Other",
            kind: .duration,
            instructions: [
                "Stand in an athletic quarter-squat position holding one rope end in each hand with arms extended.",
                "Brace your core and alternate raising and lowering each arm rapidly to create continuous fluid waves.",
                "Keep your chest upright, hips anchored, and shoulders relaxed away from your ears.",
                "Maintain the explosive tempo for the full target duration without losing spinal alignment."
            ]
        ),
        Exercise(
            id: "bench-dip",
            name: "Bench Dip",
            aliases: ["chair dip", "tricep bench dip"],
            muscleGroup: "Triceps",
            secondaryMuscles: ["Chest", "Anterior Deltoids"],
            equipment: "Bodyweight",
            category: "Bodyweight",
            kind: .weightReps,
            instructions: [
                "Sit on the edge of a flat bench with your hands placed next to your hips, gripping the bench edge.",
                "Extend your legs forward and slide your hips off the front edge of the bench.",
                "Lower your body by bending at the elbows until your upper arms are approximately parallel to the floor.",
                "Press through the palms of your hands to lock out your elbows and return to the starting position."
            ]
        ),
        Exercise(
            id: "bench-press-barbell",
            name: "Bench Press (Barbell)",
            aliases: ["barbell bench press", "flat bench", "flat barbell bench"],
            muscleGroup: "Chest",
            secondaryMuscles: ["Triceps", "Front Delts"],
            equipment: "Barbell",
            category: "Barbell",
            kind: .weightReps,
            instructions: [
                "Lie flat on the bench with eyes positioned directly under the barbell, feet planted firmly on the floor.",
                "Grip the bar slightly wider than shoulder-width apart, retract your shoulder blades, and unrack the weight.",
                "Lower the barbell under control until it lightly touches your mid-chest, keeping elbows tucked at 45 to 70 degrees.",
                "Drive the bar straight up by pressing powerfully through your chest and triceps until arms are extended."
            ]
        ),
        Exercise(
            id: "bench-press-cable",
            name: "Bench Press (Cable)",
            aliases: ["cable chest press", "flat cable press"],
            muscleGroup: "Chest",
            secondaryMuscles: ["Triceps", "Front Delts"],
            equipment: "Cable",
            category: "Cable",
            kind: .weightReps,
            instructions: [
                "Position a flat bench in the center of a dual cable crossover station with pulleys set at chest level.",
                "Lie back on the bench holding both cable handles directly above your chest.",
                "Lower your hands slowly until your chest feels a full stretch, keeping wrist joints straight.",
                "Press the handles upward and inward, squeezing your inner chest muscles firmly at the top."
            ]
        ),
        Exercise(
            id: "bench-press-dumbbell",
            name: "Bench Press (Dumbbell)",
            aliases: ["dumbbell bench press", "flat dumbbell press"],
            muscleGroup: "Chest",
            secondaryMuscles: ["Triceps", "Front Delts"],
            equipment: "Dumbbell",
            category: "Dumbbell",
            kind: .weightReps,
            instructions: [
                "Sit on the edge of a flat bench with dumbbells resting on your thighs, then kick them back as you lie down.",
                "Hold the dumbbells at chest level with wrists stacked directly above your elbows.",
                "Press the dumbbells upward until your arms are fully extended, converging slightly at the top.",
                "Lower the dumbbells slowly until you feel a comfortable stretch across your pectoral muscles."
            ]
        ),
        Exercise(
            id: "bench-press-smith-machine",
            name: "Bench Press (Smith Machine)",
            aliases: ["smith machine bench press", "smith bench"],
            muscleGroup: "Chest",
            secondaryMuscles: ["Triceps", "Front Delts"],
            equipment: "Machine",
            category: "Machine",
            kind: .weightReps,
            instructions: [
                "Position a flat bench under the smith machine bar so it aligns across your mid-chest.",
                "Lie back, grip the bar with hands slightly wider than shoulder-width, and rotate wrists to unrack.",
                "Lower the bar steadily along the guided track until it gently touches your chest.",
                "Press upward forcefully to full lockout, then re-rack the hooks safely at the end of your set."
            ]
        ),
        Exercise(
            id: "bench-press-close-grip-barbell",
            name: "Bench Press - Close Grip (Barbell)",
            aliases: ["close grip bench", "cgbp", "triceps bench press"],
            muscleGroup: "Triceps",
            secondaryMuscles: ["Chest", "Front Delts"],
            equipment: "Barbell",
            category: "Barbell",
            kind: .weightReps,
            instructions: [
                "Lie back on a flat bench and grip the barbell shoulder-width apart (roughly 12-14 inches apart).",
                "Unrack the barbell and position it steadily directly over your sternum.",
                "Lower the bar while keeping your elbows tucked tightly against your ribs to maximize tricep loading.",
                "Drive the barbell straight up to lockout, focusing on contracting your triceps at the peak."
            ]
        ),
        Exercise(
            id: "bench-press-wide-grip-barbell",
            name: "Bench Press - Wide Grip (Barbell)",
            aliases: ["wide grip bench press", "wide bench"],
            muscleGroup: "Chest",
            secondaryMuscles: ["Front Delts"],
            equipment: "Barbell",
            category: "Barbell",
            kind: .weightReps,
            instructions: [
                "Lie on the bench and place your hands approximately 3 to 4 inches wider than your normal bench press grip.",
                "Pull your shoulder blades together and press your upper back securely into the pad.",
                "Lower the barbell under control to the middle of your chest, flaring your elbows slightly wider.",
                "Press upward through your chest to complete the repetition without bouncing off the ribcage."
            ]
        ),
        Exercise(
            id: "bent-over-one-arm-row-dumbbell",
            name: "Bent Over One Arm Row (Dumbbell)",
            aliases: ["single arm dumbbell row", "one arm dumbbell row", "dumbbell lawnmower"],
            muscleGroup: "Back",
            secondaryMuscles: ["Biceps", "Rear Delts"],
            equipment: "Dumbbell",
            category: "Dumbbell",
            kind: .weightReps,
            instructions: [
                "Place your left knee and left hand firmly on a flat bench, keeping your spine flat and parallel to the floor.",
                "Hold a dumbbell in your right hand with your arm extended toward the ground.",
                "Drive your right elbow upward and backward, pulling the dumbbell toward your hip while squeezing your lats.",
                "Lower the weight smoothly back to a full dead-hang stretch before initiating the next repetition."
            ]
        ),
        Exercise(
            id: "hack-squat",
            name: "Hack Squat",
            aliases: ["machine hack squat", "hack squat machine"],
            muscleGroup: "Quads",
            secondaryMuscles: ["Glutes", "Hamstrings"],
            equipment: "Machine",
            category: "Machine",
            kind: .weightReps,
            instructions: [
                "Position your back flat against the machine backrest with your shoulders tucked under the padded shoulder supports.",
                "Place your feet shoulder-width apart in the center of the footplate and release the safety handles.",
                "Lower yourself by bending at the knees until your thighs form at least a 90-degree angle.",
                "Drive through the midfoot and heels to push the carriage back up to the starting position."
            ]
        ),
        Exercise(
            id: "hack-squat-barbell",
            name: "Hack Squat (Barbell)",
            aliases: ["behind the back deadlift", "barbell hack squat"],
            muscleGroup: "Quads",
            secondaryMuscles: ["Glutes", "Forearms"],
            equipment: "Barbell",
            category: "Barbell",
            kind: .weightReps,
            instructions: [
                "Stand directly in front of a loaded barbell with the bar resting on the floor behind your calves.",
                "Squat down and grasp the barbell behind your legs with an overhand, shoulder-width grip.",
                "Keep your chest proud and spine neutral as you stand straight up, extending your knees and hips together.",
                "Lower the barbell back to the floor under control by bending at your knees and hips."
            ]
        ),
        Exercise(
            id: "hammer-curl-band",
            name: "Hammer Curl (Band)",
            aliases: ["resistance band hammer curl", "banded hammer curl"],
            muscleGroup: "Biceps",
            secondaryMuscles: ["Forearms", "Brachialis"],
            equipment: "Other",
            category: "Other",
            kind: .weightReps,
            instructions: [
                "Stand on the center of a resistance band with feet hip-width apart and grip both ends with palms facing each other.",
                "Keep your upper arms pinned to your sides and elbows stationary.",
                "Curl the band upward with a neutral grip until your forearms reach near vertical.",
                "Slowly lower the band back down, maintaining tension on the brachialis and forearm muscles."
            ]
        ),
        Exercise(
            id: "hammer-curl-cable",
            name: "Hammer Curl (Cable)",
            aliases: ["rope hammer curl", "cable rope curl"],
            muscleGroup: "Biceps",
            secondaryMuscles: ["Forearms", "Brachialis"],
            equipment: "Cable",
            category: "Cable",
            kind: .weightReps,
            instructions: [
                "Attach a rope accessory to the lowest pulley setting of a cable column and grasp each end with a neutral grip.",
                "Step back slightly to create tension and pin your elbows against the sides of your torso.",
                "Curl your hands upward, spreading the rope ends apart at the top contraction.",
                "Lower the rope back to full arm extension with continuous tension throughout the descent."
            ]
        ),
        Exercise(
            id: "hammer-curl-dumbbell",
            name: "Hammer Curl (Dumbbell)",
            aliases: ["dumbbell hammer curl", "neutral grip curl"],
            muscleGroup: "Biceps",
            secondaryMuscles: ["Forearms", "Brachialis"],
            equipment: "Dumbbell",
            category: "Dumbbell",
            kind: .weightReps,
            instructions: [
                "Stand tall holding a dumbbell in each hand at your sides with your palms facing inwards toward each other.",
                "Keep your upper arms glued to your ribs and curl the weights up toward your shoulders simultaneously or alternating.",
                "Squeeze your biceps and brachialis at the top of the contraction for a full second.",
                "Lower the weights slowly under control back to the starting hang position."
            ]
        ),
        Exercise(
            id: "handstand-push-up",
            name: "Handstand Push Up",
            aliases: ["hspu", "wall handstand push up"],
            muscleGroup: "Shoulders",
            secondaryMuscles: ["Triceps", "Upper Chest", "Core"],
            equipment: "Bodyweight",
            category: "Bodyweight",
            kind: .weightReps,
            instructions: [
                "Kick up into a handstand against a solid wall with hands placed slightly wider than shoulder-width apart.",
                "Lock your core tight and point your toes upward to maintain a stable, rigid body line.",
                "Slowly bend your elbows to lower the crown of your head until it gently touches the floor or an abmat.",
                "Press powerfully through your palms into the floor to return to full handstand lockout."
            ]
        )
    ]

    // MARK: - Master Catalog (300+ Exercises)
    private static let masterCatalog: [(String, String, String, ExerciseKind, [String])] = [
        // CHEST (35)
        ("Incline Bench Press (Barbell)", "Chest", "Barbell", .weightReps, ["incline barbell bench"]),
        ("Incline Bench Press (Dumbbell)", "Chest", "Dumbbell", .weightReps, ["incline db press"]),
        ("Decline Bench Press (Barbell)", "Chest", "Barbell", .weightReps, ["decline barbell bench"]),
        ("Decline Bench Press (Dumbbell)", "Chest", "Dumbbell", .weightReps, ["decline db press"]),
        ("Chest Fly (Dumbbell)", "Chest", "Dumbbell", .weightReps, ["flat dumbbell fly"]),
        ("Incline Chest Fly (Dumbbell)", "Chest", "Dumbbell", .weightReps, ["incline dumbbell fly"]),
        ("Decline Chest Fly (Dumbbell)", "Chest", "Dumbbell", .weightReps, ["decline dumbbell fly"]),
        ("Cable Crossover", "Chest", "Cable", .weightReps, ["cable fly", "high cable fly"]),
        ("Low Cable Crossover", "Chest", "Cable", .weightReps, ["low to high cable fly"]),
        ("Middle Cable Fly", "Chest", "Cable", .weightReps, ["mid cable fly"]),
        ("Chest Press (Machine)", "Chest", "Machine", .weightReps, ["seated machine chest press"]),
        ("Incline Chest Press (Machine)", "Chest", "Machine", .weightReps, ["incline machine press"]),
        ("Decline Chest Press (Machine)", "Chest", "Machine", .weightReps, ["decline machine press"]),
        ("Pec Deck (Machine)", "Chest", "Machine", .weightReps, ["seated machine pec fly"]),
        ("Push Up", "Chest", "Bodyweight", .bodyweight, ["press up", "standard pushup"]),
        ("Diamond Push Up", "Chest", "Bodyweight", .bodyweight, ["close grip push up"]),
        ("Incline Push Up", "Chest", "Bodyweight", .bodyweight, ["elevated pushup"]),
        ("Decline Push Up", "Chest", "Bodyweight", .bodyweight, ["feet elevated pushup"]),
        ("Deficit Push Up", "Chest", "Bodyweight", .bodyweight, ["deep push up"]),
        ("Chest Dip", "Chest", "Bodyweight", .weightReps, ["forward leaning dip"]),
        ("Floor Press (Barbell)", "Chest", "Barbell", .weightReps, ["barbell floor press"]),
        ("Floor Press (Dumbbell)", "Chest", "Dumbbell", .weightReps, ["dumbbell floor press"]),
        ("Dumbbell Pullover", "Chest", "Dumbbell", .weightReps, ["straight arm pullover"]),
        ("Barbell Pullover", "Chest", "Barbell", .weightReps, ["barbell pullover"]),
        ("Svend Press", "Chest", "Other", .weightReps, ["plate squeeze press"]),
        ("Plate Press", "Chest", "Other", .weightReps, ["pinch press"]),
        ("Single Arm Dumbbell Bench Press", "Chest", "Dumbbell", .weightReps, ["one arm db bench"]),
        ("Single Arm Cable Chest Press", "Chest", "Cable", .weightReps, ["unilateral cable press"]),
        ("Guillotine Press", "Chest", "Barbell", .weightReps, ["neck bench press"]),
        ("Kettlebell Floor Press", "Chest", "Kettlebell", .weightReps, ["kb floor press"]),
        ("Kettlebell Chest Fly", "Chest", "Kettlebell", .weightReps, ["kb fly"]),
        ("Wide Grip Push Up", "Chest", "Bodyweight", .bodyweight, ["wide pushup"]),
        ("Archer Push Up", "Chest", "Bodyweight", .bodyweight, ["side to side pushup"]),
        ("Clap Push Up", "Chest", "Bodyweight", .bodyweight, ["plyometric pushup"]),
        ("Ring Push Up", "Chest", "Bodyweight", .bodyweight, ["gymnastic ring pushup"]),

        // BACK & LATS (40)
        ("Deadlift (Barbell)", "Back", "Barbell", .weightReps, ["conventional deadlift"]),
        ("Deadlift (Dumbbell)", "Back", "Dumbbell", .weightReps, ["db deadlift"]),
        ("Deadlift (Trap Bar)", "Back", "Barbell", .weightReps, ["hex bar deadlift"]),
        ("Sumo Deadlift (Barbell)", "Back", "Barbell", .weightReps, ["sumo pull"]),
        ("Snatch Grip Deadlift", "Back", "Barbell", .weightReps, ["wide grip deadlift"]),
        ("Romanian Deadlift (Barbell)", "Back", "Barbell", .weightReps, ["rdl", "barbell rdl"]),
        ("Romanian Deadlift (Dumbbell)", "Back", "Dumbbell", .weightReps, ["db rdl"]),
        ("Bent Over Row (Barbell)", "Back", "Barbell", .weightReps, ["barbell row", "pendlay row"]),
        ("Bent Over Row (Dumbbell)", "Back", "Dumbbell", .weightReps, ["two arm dumbbell row"]),
        ("Pendlay Row", "Back", "Barbell", .weightReps, ["dead stop barbell row"]),
        ("Underhand Barbell Row", "Back", "Barbell", .weightReps, ["yates row"]),
        ("T-Bar Row", "Back", "Other", .weightReps, ["landmine t-bar row"]),
        ("Chest Supported Row (Machine)", "Back", "Machine", .weightReps, ["incline machine row"]),
        ("Chest Supported Row (Dumbbell)", "Back", "Dumbbell", .weightReps, ["incline bench db row"]),
        ("Pull-Up", "Back", "Bodyweight", .bodyweight, ["overhand pullup"]),
        ("Chin-Up", "Back", "Bodyweight", .bodyweight, ["underhand chinup"]),
        ("Neutral Grip Pull-Up", "Back", "Bodyweight", .bodyweight, ["parallel grip pullup"]),
        ("Assisted Pull-Up", "Back", "Bodyweight", .assisted, ["machine assisted pull up"]),
        ("Lat Pulldown (Cable)", "Back", "Cable", .weightReps, ["wide grip lat pulldown"]),
        ("Close Grip Lat Pulldown", "Back", "Cable", .weightReps, ["v-bar lat pulldown"]),
        ("Underhand Lat Pulldown", "Back", "Cable", .weightReps, ["reverse grip pulldown"]),
        ("Straight Arm Lat Pulldown", "Back", "Cable", .weightReps, ["rope pullover", "cable lat sweep"]),
        ("Seated Cable Row", "Back", "Cable", .weightReps, ["cable row", "v bar row"]),
        ("Wide Grip Cable Row", "Back", "Cable", .weightReps, ["lat focused cable row"]),
        ("Single Arm Cable Row", "Back", "Cable", .weightReps, ["one arm cable row"]),
        ("Meadows Row", "Back", "Barbell", .weightReps, ["landmine meadows row"]),
        ("Kroc Row", "Back", "Dumbbell", .weightReps, ["heavy dumbbell row"]),
        ("Face Pull (Cable)", "Back", "Cable", .weightReps, ["rope face pull"]),
        ("Inverted Row", "Back", "Bodyweight", .bodyweight, ["australian pullup"]),
        ("Rack Pull", "Back", "Barbell", .weightReps, ["block pull"]),
        ("Good Morning (Barbell)", "Back", "Barbell", .weightReps, ["barbell good morning"]),
        ("Shrug (Barbell)", "Back", "Barbell", .weightReps, ["barbell trap shrug"]),
        ("Shrug (Dumbbell)", "Back", "Dumbbell", .weightReps, ["db shrug"]),
        ("Shrug (Cable)", "Back", "Cable", .weightReps, ["cable shrug"]),
        ("Shrug (Smith Machine)", "Back", "Machine", .weightReps, ["smith shrug"]),
        ("Behind The Back Shrug", "Back", "Barbell", .weightReps, ["haney shrug"]),
        ("Single Arm Lat Pulldown", "Back", "Cable", .weightReps, ["one arm lat pulldown"]),
        ("Reverse Hyperextension", "Back", "Machine", .weightReps, ["reverse hyper"]),
        ("Seal Row", "Back", "Barbell", .weightReps, ["bench elevated row"]),
        ("Kettlebell Swing", "Back", "Kettlebell", .weightReps, ["russian kb swing"]),

        // SHOULDERS & TRAPS (35)
        ("Overhead Press (Barbell)", "Shoulders", "Barbell", .weightReps, ["strict press", "military press", "ohp"]),
        ("Shoulder Press (Dumbbell)", "Shoulders", "Dumbbell", .weightReps, ["seated dumbbell press"]),
        ("Shoulder Press (Machine)", "Shoulders", "Machine", .weightReps, ["seated shoulder press"]),
        ("Shoulder Press (Smith Machine)", "Shoulders", "Machine", .weightReps, ["smith overhead press"]),
        ("Push Press", "Shoulders", "Barbell", .weightReps, ["barbell push press"]),
        ("Behind The Neck Press", "Shoulders", "Barbell", .weightReps, ["btn press"]),
        ("Lateral Raise (Dumbbell)", "Shoulders", "Dumbbell", .weightReps, ["side lateral raise"]),
        ("Lateral Raise (Cable)", "Shoulders", "Cable", .weightReps, ["cable side raise"]),
        ("Lateral Raise (Machine)", "Shoulders", "Machine", .weightReps, ["machine side deltoid"]),
        ("Incline Lateral Raise (Dumbbell)", "Shoulders", "Dumbbell", .weightReps, ["leaning lateral raise"]),
        ("Front Raise (Dumbbell)", "Shoulders", "Dumbbell", .weightReps, ["db front raise"]),
        ("Front Raise (Barbell)", "Shoulders", "Barbell", .weightReps, ["barbell front raise"]),
        ("Front Raise (Cable)", "Shoulders", "Cable", .weightReps, ["low cable front raise"]),
        ("Front Raise (Plate)", "Shoulders", "Other", .weightReps, ["steering wheel raise"]),
        ("Rear Delt Fly (Dumbbell)", "Shoulders", "Dumbbell", .weightReps, ["bent over rear delt raise"]),
        ("Rear Delt Fly (Cable)", "Shoulders", "Cable", .weightReps, ["cable rear delt crossover"]),
        ("Rear Delt Fly (Machine)", "Shoulders", "Machine", .weightReps, ["reverse pec deck"]),
        ("Upright Row (Barbell)", "Shoulders", "Barbell", .weightReps, ["barbell upright row"]),
        ("Upright Row (Dumbbell)", "Shoulders", "Dumbbell", .weightReps, ["db upright row"]),
        ("Upright Row (Cable)", "Shoulders", "Cable", .weightReps, ["rope upright row"]),
        ("Cuban Press", "Shoulders", "Dumbbell", .weightReps, ["rotator cuff press"]),
        ("Lu Raise", "Shoulders", "Dumbbell", .weightReps, ["olympic lateral raise"]),
        ("Pike Push Up", "Shoulders", "Bodyweight", .bodyweight, ["elevated pike pushup"]),
        ("Kettlebell Overhead Press", "Shoulders", "Kettlebell", .weightReps, ["single arm kb press"]),
        ("Kettlebell Snatch", "Shoulders", "Kettlebell", .weightReps, ["kb snatch"]),
        ("Landmine Shoulder Press", "Shoulders", "Barbell", .weightReps, ["single arm landmine press"]),
        ("Cable External Rotation", "Shoulders", "Cable", .weightReps, ["rotator cuff external"]),
        ("Cable Internal Rotation", "Shoulders", "Cable", .weightReps, ["rotator cuff internal"]),
        ("Scaption Raise", "Shoulders", "Dumbbell", .weightReps, ["y raise"]),
        ("W-Raise", "Shoulders", "Dumbbell", .weightReps, ["prone w raise"]),
        ("Bradford Press", "Shoulders", "Barbell", .weightReps, ["back and forth press"]),
        ("Viking Press", "Shoulders", "Machine", .weightReps, ["viking attachment press"]),
        ("Seated Arnold Press", "Shoulders", "Dumbbell", .weightReps, ["seated rotating press"]),
        ("Side Lying Lateral Raise", "Shoulders", "Dumbbell", .weightReps, ["bench side raise"]),
        ("Kettlebell Halo", "Shoulders", "Kettlebell", .weightReps, ["shoulder halo"]),

        // BICEPS & FOREARMS (35)
        ("Bicep Curl (Barbell)", "Bicep", "Barbell", .weightReps, ["straight bar curl"]),
        ("Bicep Curl (Dumbbell)", "Bicep", "Dumbbell", .weightReps, ["standing dumbbell curl"]),
        ("Bicep Curl (Cable)", "Bicep", "Cable", .weightReps, ["cable curl"]),
        ("Bicep Curl (Machine)", "Bicep", "Machine", .weightReps, ["seated curl machine"]),
        ("EZ Bar Bicep Curl", "Bicep", "Barbell", .weightReps, ["ez curl"]),
        ("Incline Bicep Curl (Dumbbell)", "Bicep", "Dumbbell", .weightReps, ["incline db curl"]),
        ("Preacher Curl (EZ Bar)", "Bicep", "Barbell", .weightReps, ["scott curl"]),
        ("Preacher Curl (Dumbbell)", "Bicep", "Dumbbell", .weightReps, ["single arm preacher curl"]),
        ("Preacher Curl (Machine)", "Bicep", "Machine", .weightReps, ["machine preacher curl"]),
        ("Concentration Curl (Dumbbell)", "Bicep", "Dumbbell", .weightReps, ["seated concentration curl"]),
        ("Spider Curl (Barbell)", "Bicep", "Barbell", .weightReps, ["chest supported curl"]),
        ("Spider Curl (Dumbbell)", "Bicep", "Dumbbell", .weightReps, ["db spider curl"]),
        ("Cross Body Hammer Curl", "Bicep", "Dumbbell", .weightReps, ["pinwheel curl"]),
        ("Cable Rope Curl", "Bicep", "Cable", .weightReps, ["cable hammer curl"]),
        ("High Cable Curl", "Bicep", "Cable", .weightReps, ["overhead cable bicep curl"]),
        ("Reverse Curl (Barbell)", "Forearms", "Barbell", .weightReps, ["overhand barbell curl"]),
        ("Reverse Curl (EZ Bar)", "Forearms", "Barbell", .weightReps, ["overhand ez curl"]),
        ("Reverse Curl (Cable)", "Forearms", "Cable", .weightReps, ["cable reverse curl"]),
        ("Wrist Curl (Barbell)", "Forearms", "Barbell", .weightReps, ["barbell wrist curl"]),
        ("Wrist Curl (Dumbbell)", "Forearms", "Dumbbell", .weightReps, ["dumbbell wrist curl"]),
        ("Reverse Wrist Curl (Barbell)", "Forearms", "Barbell", .weightReps, ["barbell extension wrist curl"]),
        ("Reverse Wrist Curl (Dumbbell)", "Forearms", "Dumbbell", .weightReps, ["dumbbell extension wrist curl"]),
        ("Farmers Walk", "Forearms", "Dumbbell", .weightReps, ["heavy farmers carry"]),
        ("Trap Bar Carry", "Forearms", "Barbell", .weightReps, ["hex bar carry"]),
        ("Plate Pinch Hold", "Forearms", "Other", .duration, ["pinch grip"]),
        ("Dead Hang", "Forearms", "Bodyweight", .duration, ["pullup bar hang"]),
        ("Zottman Curl", "Bicep", "Dumbbell", .weightReps, ["rotational curl"]),
        ("Drag Curl (Barbell)", "Bicep", "Barbell", .weightReps, ["barbell drag curl"]),
        ("Drag Curl (Smith Machine)", "Bicep", "Machine", .weightReps, ["smith drag curl"]),
        ("21s Bicep Curl", "Bicep", "Barbell", .weightReps, ["twenty ones"]),
        ("Bayesian Cable Curl", "Bicep", "Cable", .weightReps, ["facing away cable curl"]),
        ("Waiter Curl", "Bicep", "Dumbbell", .weightReps, ["single dumbbell curl"]),
        ("Kettlebell Bicep Curl", "Bicep", "Kettlebell", .weightReps, ["kb curl"]),
        ("Towel Pull-Up", "Forearms", "Bodyweight", .bodyweight, ["grip strength pullup"]),
        ("Wrist Roller", "Forearms", "Other", .weightReps, ["forearm roller"]),

        // TRICEPS (30)
        ("Tricep Pushdown (Cable)", "Triceps", "Cable", .weightReps, ["rope pushdown", "bar pushdown"]),
        ("Tricep Pushdown - V Bar", "Triceps", "Cable", .weightReps, ["v bar pushdown"]),
        ("Tricep Pushdown - Straight Bar", "Triceps", "Cable", .weightReps, ["straight bar pushdown"]),
        ("Skull Crusher (Barbell)", "Triceps", "Barbell", .weightReps, ["lying triceps extension"]),
        ("Skull Crusher (Dumbbell)", "Triceps", "Dumbbell", .weightReps, ["lying db extension"]),
        ("Overhead Tricep Extension (Cable)", "Triceps", "Cable", .weightReps, ["cable french press"]),
        ("Overhead Tricep Extension (Dumbbell)", "Triceps", "Dumbbell", .weightReps, ["seated db overhead extension"]),
        ("Overhead Tricep Extension (Barbell)", "Triceps", "Barbell", .weightReps, ["seated barbell overhead extension"]),
        ("Single Arm Overhead Tricep Extension", "Triceps", "Dumbbell", .weightReps, ["one arm overhead extension"]),
        ("Tricep Kickback (Dumbbell)", "Triceps", "Dumbbell", .weightReps, ["dumbbell kickback"]),
        ("Tricep Kickback (Cable)", "Triceps", "Cable", .weightReps, ["cable kickback"]),
        ("Tricep Dip (Parallel Bars)", "Triceps", "Bodyweight", .weightReps, ["upright dip"]),
        ("Assisted Tricep Dip", "Triceps", "Bodyweight", .assisted, ["machine assisted dip"]),
        ("Tricep Extension (Machine)", "Triceps", "Machine", .weightReps, ["seated machine tricep extension"]),
        ("Tate Press", "Triceps", "Dumbbell", .weightReps, ["elbows out tricep press"]),
        ("JM Press", "Triceps", "Barbell", .weightReps, ["jm bench press"]),
        ("Single Arm Cable Pushdown", "Triceps", "Cable", .weightReps, ["one arm cable pushdown"]),
        ("Cross Body Cable Tricep Extension", "Triceps", "Cable", .weightReps, ["unilateral tricep extension"]),
        ("Incline Tricep Extension (EZ Bar)", "Triceps", "Barbell", .weightReps, ["incline skull crusher"]),
        ("Decline Tricep Extension (EZ Bar)", "Triceps", "Barbell", .weightReps, ["decline skull crusher"]),
        ("Diamond Push Up (Triceps)", "Triceps", "Bodyweight", .bodyweight, ["triangle pushup"]),
        ("Bodyweight Tricep Extension", "Triceps", "Bodyweight", .bodyweight, ["bench tricep extension"]),
        ("Floor Tricep Extension (Dumbbell)", "Triceps", "Dumbbell", .weightReps, ["floor skull crusher"]),
        ("Reverse Grip Tricep Pushdown", "Triceps", "Cable", .weightReps, ["underhand pushdown"]),
        ("Board Press", "Triceps", "Barbell", .weightReps, ["2 board bench press"]),
        ("Dumbbell Overhead French Press", "Triceps", "Dumbbell", .weightReps, ["two hand overhead extension"]),
        ("Tricep Pressdown (Band)", "Triceps", "Other", .weightReps, ["banded pushdown"]),
        ("Smith Machine Close Grip Bench", "Triceps", "Machine", .weightReps, ["smith cgbp"]),
        ("Kettlebell Overhead Tricep Extension", "Triceps", "Kettlebell", .weightReps, ["kb overhead extension"]),
        ("Ring Dips", "Triceps", "Bodyweight", .weightReps, ["gymnastic ring dips"]),

        // QUADS & CALVES (35)
        ("Barbell Back Squat", "Quads", "Barbell", .weightReps, ["back squat", "squat"]),
        ("Front Squat (Barbell)", "Quads", "Barbell", .weightReps, ["clean grip squat"]),
        ("Box Squat (Barbell)", "Quads", "Barbell", .weightReps, ["squat to box"]),
        ("Zercher Squat", "Quads", "Barbell", .weightReps, ["crook elbow squat"]),
        ("Safety Bar Squat", "Quads", "Barbell", .weightReps, ["ssb squat"]),
        ("Goblet Squat (Dumbbell)", "Quads", "Dumbbell", .weightReps, ["dumbbell goblet squat"]),
        ("Goblet Squat (Kettlebell)", "Quads", "Kettlebell", .weightReps, ["kettlebell goblet squat"]),
        ("Leg Press (Machine)", "Quads", "Machine", .weightReps, ["45 degree leg press"]),
        ("Horizontal Leg Press", "Quads", "Machine", .weightReps, ["seated cable leg press"]),
        ("Leg Extension (Machine)", "Quads", "Machine", .weightReps, ["quad extension"]),
        ("Single Leg Extension", "Quads", "Machine", .weightReps, ["unilateral leg extension"]),
        ("Sissy Squat", "Quads", "Bodyweight", .weightReps, ["quad lean squat"]),
        ("Walking Lunge (Barbell)", "Quads", "Barbell", .weightReps, ["barbell walking lunge"]),
        ("Walking Lunge (Dumbbell)", "Quads", "Dumbbell", .weightReps, ["db walking lunge"]),
        ("Reverse Lunge (Barbell)", "Quads", "Barbell", .weightReps, ["barbell reverse lunge"]),
        ("Reverse Lunge (Dumbbell)", "Quads", "Dumbbell", .weightReps, ["db reverse lunge"]),
        ("Forward Lunge (Dumbbell)", "Quads", "Dumbbell", .weightReps, ["static lunge"]),
        ("Step-Up (Dumbbell)", "Quads", "Dumbbell", .weightReps, ["box step up"]),
        ("Step-Up (Barbell)", "Quads", "Barbell", .weightReps, ["barbell step up"]),
        ("Bulgarian Split Squat (Barbell)", "Quads", "Barbell", .weightReps, ["barbell rfess"]),
        ("Pistol Squat", "Quads", "Bodyweight", .bodyweight, ["single leg squat"]),
        ("Air Squat", "Quads", "Bodyweight", .bodyweight, ["bodyweight squat"]),
        ("Jump Squat", "Quads", "Bodyweight", .bodyweight, ["plyo squat"]),
        ("Calf Raise (Standing)", "Calves", "Machine", .weightReps, ["standing calf raise"]),
        ("Calf Raise (Seated)", "Calves", "Machine", .weightReps, ["seated calf raise"]),
        ("Calf Raise (Leg Press)", "Calves", "Machine", .weightReps, ["toe press"]),
        ("Single Leg Calf Raise (Dumbbell)", "Calves", "Dumbbell", .weightReps, ["unilateral calf raise"]),
        ("Donkey Calf Raise", "Calves", "Machine", .weightReps, ["bent over calf raise"]),
        ("Tibialis Raise", "Calves", "Bodyweight", .weightReps, ["toe raise"]),
        ("Smith Machine Squat", "Quads", "Machine", .weightReps, ["smith squat"]),
        ("Smith Machine Split Squat", "Quads", "Machine", .weightReps, ["smith lunge"]),
        ("Overhead Squat (Barbell)", "Quads", "Barbell", .weightReps, ["olympic overhead squat"]),
        ("Jefferson Squat", "Quads", "Barbell", .weightReps, ["straddle deadlift"]),
        ("Wall Sit", "Quads", "Bodyweight", .duration, ["static wall hold"]),
        ("Kettlebell Front Squat", "Quads", "Kettlebell", .weightReps, ["double kb squat"]),

        // HAMSTRINGS & GLUTES (35)
        ("Hip Thrust (Barbell)", "Glutes", "Barbell", .weightReps, ["barbell hip thrust"]),
        ("Hip Thrust (Dumbbell)", "Glutes", "Dumbbell", .weightReps, ["db hip thrust"]),
        ("Hip Thrust (Machine)", "Glutes", "Machine", .weightReps, ["machine hip thrust"]),
        ("Single Leg Hip Thrust", "Glutes", "Bodyweight", .weightReps, ["unilateral hip thrust"]),
        ("Glute Bridge (Barbell)", "Glutes", "Barbell", .weightReps, ["floor glute bridge"]),
        ("Glute Bridge (Bodyweight)", "Glutes", "Bodyweight", .bodyweight, ["standard glute bridge"]),
        ("Lying Leg Curl (Machine)", "Hamstrings", "Machine", .weightReps, ["prone hamstring curl"]),
        ("Seated Leg Curl (Machine)", "Hamstrings", "Machine", .weightReps, ["seated hamstring curl"]),
        ("Standing Leg Curl (Machine)", "Hamstrings", "Machine", .weightReps, ["single leg curl"]),
        ("Nordic Hamstring Curl", "Hamstrings", "Bodyweight", .bodyweight, ["nordic drop"]),
        ("Glute Ham Raise", "Hamstrings", "Machine", .weightReps, ["ghr"]),
        ("Stiff Leg Deadlift (Barbell)", "Hamstrings", "Barbell", .weightReps, ["sldl"]),
        ("Stiff Leg Deadlift (Dumbbell)", "Hamstrings", "Dumbbell", .weightReps, ["db sldl"]),
        ("Single Leg Romanian Deadlift (Dumbbell)", "Hamstrings", "Dumbbell", .weightReps, ["single leg rdl"]),
        ("Single Leg Romanian Deadlift (Kettlebell)", "Hamstrings", "Kettlebell", .weightReps, ["kb single leg rdl"]),
        ("Cable Pull Through", "Glutes", "Cable", .weightReps, ["rope pull through"]),
        ("Cable Glute Kickback", "Glutes", "Cable", .weightReps, ["ankle strap kickback"]),
        ("Hip Abduction (Machine)", "Glutes", "Machine", .weightReps, ["outer thigh machine"]),
        ("Hip Adduction (Machine)", "Glutes", "Machine", .weightReps, ["inner thigh machine"]),
        ("Cable Hip Abduction", "Glutes", "Cable", .weightReps, ["cable outer thigh"]),
        ("Band Hip Abduction", "Glutes", "Other", .weightReps, ["booty band abduction"]),
        ("Clamshell", "Glutes", "Bodyweight", .weightReps, ["side lying clamshell"]),
        ("Bulgarian Split Squat (Dumbbell)", "Glutes", "Dumbbell", .weightReps, ["rear foot elevated split squat"]),
        ("Curtsy Lunge (Dumbbell)", "Glutes", "Dumbbell", .weightReps, ["curtsy lunge"]),
        ("Frog Pumps", "Glutes", "Bodyweight", .weightReps, ["feet together bridge"]),
        ("Deficit Romanian Deadlift", "Hamstrings", "Barbell", .weightReps, ["elevated rdl"]),
        ("Swiss Ball Leg Curl", "Hamstrings", "Other", .weightReps, ["stability ball hamstring curl"]),
        ("Slider Leg Curl", "Hamstrings", "Other", .weightReps, ["towel leg curl"]),
        ("Kettlebell Deadlift", "Hamstrings", "Kettlebell", .weightReps, ["kb rdl"]),
        ("Banded Good Morning", "Hamstrings", "Other", .weightReps, ["band good morning"]),
        ("Side Lunge (Dumbbell)", "Glutes", "Dumbbell", .weightReps, ["lateral lunge"]),
        ("Donkey Kick", "Glutes", "Bodyweight", .weightReps, ["quadruped kickback"]),
        ("Fire Hydrant", "Glutes", "Bodyweight", .weightReps, ["side leg raise"]),
        ("Kettlebell Hip Thrust", "Glutes", "Kettlebell", .weightReps, ["kb bridge"]),
        ("Barbell Straddle Lift", "Hamstrings", "Barbell", .weightReps, ["jefferson pull"]),

        // CORE & ABS (35)
        ("Plank", "Abs", "Bodyweight", .duration, ["forearm plank"]),
        ("Side Plank", "Abs", "Bodyweight", .duration, ["lateral plank"]),
        ("Hanging Leg Raise", "Abs", "Bodyweight", .bodyweight, ["toes to bar"]),
        ("Hanging Knee Raise", "Abs", "Bodyweight", .bodyweight, ["captain's chair knee raise"]),
        ("Captains Chair Leg Raise", "Abs", "Bodyweight", .bodyweight, ["dip station leg raise"]),
        ("Cable Crunch", "Abs", "Cable", .weightReps, ["kneeling rope crunch"]),
        ("Decline Crunch", "Abs", "Bodyweight", .weightReps, ["decline sit up"]),
        ("Crunch", "Abs", "Bodyweight", .weightReps, ["floor crunch"]),
        ("Sit-Up", "Abs", "Bodyweight", .weightReps, ["standard situp"]),
        ("Bicycle Crunch", "Abs", "Bodyweight", .weightReps, ["cross body crunch"]),
        ("Russian Twist", "Abs", "Bodyweight", .weightReps, ["medicine ball twist"]),
        ("Cable Woodchopper", "Abs", "Cable", .weightReps, ["rotational woodchop"]),
        ("Reverse Crunch", "Abs", "Bodyweight", .bodyweight, ["pelvic curl"]),
        ("Dragon Flag", "Abs", "Bodyweight", .bodyweight, ["bruce lee abs"]),
        ("L-Sit", "Abs", "Bodyweight", .duration, ["gymnastic l-sit"]),
        ("V-Up", "Abs", "Bodyweight", .bodyweight, ["pike crunch"]),
        ("Hollow Body Hold", "Abs", "Bodyweight", .duration, ["gymnastic hollow"]),
        ("Dead Bug", "Abs", "Bodyweight", .weightReps, ["opposite arm leg reach"]),
        ("Bird Dog", "Abs", "Bodyweight", .weightReps, ["quadruped cross reach"]),
        ("Pallof Press", "Abs", "Cable", .weightReps, ["anti rotation press"]),
        ("Landmine 180", "Abs", "Barbell", .weightReps, ["landmine twist"]),
        ("Ab Crunch (Machine)", "Abs", "Machine", .weightReps, ["seated machine crunch"]),
        ("Rotary Torso (Machine)", "Abs", "Machine", .weightReps, ["torso rotation"]),
        ("Toe Touches", "Abs", "Bodyweight", .weightReps, ["vertical leg toe touch"]),
        ("Mountain Climbers", "Abs", "Bodyweight", .duration, ["floor mountain climber"]),
        ("Flutter Kicks", "Abs", "Bodyweight", .duration, ["swimming kick"]),
        ("Scissor Kicks", "Abs", "Bodyweight", .duration, ["horizontal scissors"]),
        ("Vacuum", "Abs", "Bodyweight", .duration, ["stomach vacuum"]),
        ("Swiss Ball Crunch", "Abs", "Other", .weightReps, ["stability ball crunch"]),
        ("Standing Cable Oblique Crunch", "Abs", "Cable", .weightReps, ["side bend cable"]),
        ("Dumbbell Side Bend", "Abs", "Dumbbell", .weightReps, ["oblique side bend"]),
        ("Barbell Rollout", "Abs", "Barbell", .weightReps, ["barbell wheel rollout"]),
        ("Hanging Windshield Wiper", "Abs", "Bodyweight", .bodyweight, ["bar wipers"]),
        ("Windmill (Kettlebell)", "Abs", "Kettlebell", .weightReps, ["kb windmill"]),
        ("Turkish Get-Up", "Abs", "Kettlebell", .weightReps, ["tgu"]),

        // CARDIO & OLYMPIC (30)
        ("Run", "Cardio", "None", .distanceDuration, ["outdoor run", "jogging"]),
        ("Treadmill Running", "Cardio", "Machine", .distanceDuration, ["treadmill run"]),
        ("Cycling", "Cardio", "Machine", .distanceDuration, ["stationary bike", "spin bike"]),
        ("Rowing Machine", "Cardio", "Machine", .distanceDuration, ["concept2 row", "ergometer"]),
        ("Elliptical", "Cardio", "Machine", .distanceDuration, ["cross trainer"]),
        ("Stair Climber", "Cardio", "Machine", .duration, ["stairmaster"]),
        ("Jump Rope", "Cardio", "Other", .duration, ["skipping rope"]),
        ("Burpees", "Cardio", "Bodyweight", .weightReps, ["chest to ground burpee"]),
        ("Box Jumps", "Cardio", "Other", .weightReps, ["plyo box jump"]),
        ("Jumping Jacks", "Cardio", "Bodyweight", .duration, ["star jumps"]),
        ("Assault Bike", "Cardio", "Machine", .duration, ["air bike", "echo bike"]),
        ("SkiErg", "Cardio", "Machine", .distanceDuration, ["concept2 skierg"]),
        ("Sled Push", "Cardio", "Other", .weightReps, ["prowler push"]),
        ("Sled Pull", "Cardio", "Other", .weightReps, ["backward sled drag"]),
        ("Swimming", "Cardio", "None", .distanceDuration, ["lap swimming"]),
        ("Power Clean", "Full Body", "Barbell", .weightReps, ["barbell clean"]),
        ("Hang Clean", "Full Body", "Barbell", .weightReps, ["hang power clean"]),
        ("Clean and Jerk", "Full Body", "Barbell", .weightReps, ["olympic clean and jerk"]),
        ("Snatch (Barbell)", "Full Body", "Barbell", .weightReps, ["olympic snatch"]),
        ("Hang Snatch", "Full Body", "Barbell", .weightReps, ["hang power snatch"]),
        ("Kettlebell Clean and Press", "Full Body", "Kettlebell", .weightReps, ["kb clean & press"]),
        ("Kettlebell High Pull", "Full Body", "Kettlebell", .weightReps, ["kb sumo high pull"]),
        ("Dumbbell Snatch", "Full Body", "Dumbbell", .weightReps, ["alternating db snatch"]),
        ("Dumbbell Clean and Press", "Full Body", "Dumbbell", .weightReps, ["db clean & press"]),
        ("Thruster (Barbell)", "Full Body", "Barbell", .weightReps, ["squat to overhead press"]),
        ("Thruster (Dumbbell)", "Full Body", "Dumbbell", .weightReps, ["db thruster"]),
        ("Tire Flip", "Full Body", "Other", .weightReps, ["heavy tire flip"]),
        ("Kettlebell Goblet Carry", "Full Body", "Kettlebell", .duration, ["kb chest carry"]),
        ("Sandbag Carry", "Full Body", "Other", .duration, ["bear hug sandbag carry"]),
        ("Rucking", "Cardio", "Other", .distanceDuration, ["weighted walk", "ruck march"])
    ]

    private static let catalogInstructions: [String: [String]] = [
        "21s Bicep Curl": [
            "Stand holding a barbell with an underhand grip at shoulder-width and elbows pinned to your sides.",
            "Perform 7 half-reps from the bottom hang up to 90 degrees, then 7 half-reps from 90 degrees to the top.",
            "Finish immediately with 7 full-range curls from the bottom all the way to shoulder height.",
            "Keep your torso still throughout all 21 reps without swinging your lower back."
        ],
        "Ab Crunch (Machine)": [
            "Sit upright in the ab crunch machine, place your feet under the pads, and grip the handles near your shoulders.",
            "Brace your core and flex your spine forward, curling your ribcage down toward your pelvis.",
            "Squeeze your abs hard at the bottom of the crunch for a brief pause without pulling with your arms.",
            "Return slowly to the starting position while keeping tension on your abdominals."
        ],
        "Air Squat": [
            "Stand with feet shoulder-width apart, toes turned slightly outward, and arms extended or hands at your chest.",
            "Push your hips back and bend your knees to lower down until your thighs are at least parallel to the floor.",
            "Keep your chest proud, knees tracking over your toes, and heels flat on the ground.",
            "Drive through your whole foot to stand back up to full hip extension."
        ],
        "Archer Push Up": [
            "Assume a push-up position with your hands placed much wider than shoulder-width and fingers angled slightly out.",
            "Lower your chest toward your right hand by bending your right elbow while keeping your left arm straight.",
            "Pause briefly at the bottom with your chest close to your right hand.",
            "Press powerfully back up to the center and repeat toward your left hand."
        ],
        "Assault Bike": [
            "Adjust the seat height so your leg has a slight bend at the bottom of the pedal stroke and grip the moving handles.",
            "Push and pull the handles rhythmically while pedaling smoothly with your legs.",
            "Maintain an upright posture and keep your core braced rather than hunching over.",
            "Sustain your target pace or interval intensity for the prescribed duration."
        ],
        "Assisted Pull-Up": [
            "Select the counterweight on the assisted pull-up machine, kneel or stand on the platform, and grip the handles wider than shoulder-width.",
            "Hang with arms extended and depress your shoulder blades before pulling.",
            "Pull your chest toward the bar by driving your elbows down and back.",
            "Lower yourself slowly back to full arm extension without letting the platform bounce."
        ],
        "Assisted Tricep Dip": [
            "Select the counterweight on the assisted dip machine, kneel or stand on the pad, and grip the parallel bars.",
            "Keep your torso upright to emphasize your triceps and lock your shoulders down.",
            "Bend your elbows straight back to lower yourself until your upper arms are parallel to the floor.",
            "Press through your palms back to full arm extension."
        ],
        "Band Hip Abduction": [
            "Place a resistance band just above your knees (or around your ankles) and stand tall or sit on a bench.",
            "Keep your core braced and feet planted (if seated) or balance on one leg (if standing).",
            "Push your knees outward against the band's tension by squeezing your outer glutes.",
            "Pause briefly at peak abduction, then return slowly under control."
        ],
        "Banded Good Morning": [
            "Step onto a heavy resistance band with feet shoulder-width apart and loop the top of the band behind your neck/traps.",
            "Keep a soft bend in your knees, brace your core, and lift your chest.",
            "Hinge your hips backward until your torso is nearly parallel to the floor with a flat back.",
            "Drive your hips forward against the band tension to stand tall and squeeze your glutes."
        ],
        "Barbell Back Squat": [
            "Position a barbell across your upper traps, grip the bar tightly, and step back with feet shoulder-width apart.",
            "Take a deep breath into your belly, brace your core, and sit down and back into a deep squat.",
            "Descend until your hip crease drops below knee level while keeping your chest up and knees tracking outward.",
            "Drive powerfully through mid-foot to stand back up to full lockout."
        ],
        "Barbell Pullover": [
            "Lie flat on a bench with your feet planted and hold a barbell above your chest with a shoulder-width overhand grip.",
            "Keep a slight, fixed bend in your elbows and lower the bar slowly in an arc behind your head.",
            "Descend until you feel a deep stretch across your chest and lats without arching your lower back excessively.",
            "Pull the bar back over your chest along the same arc by contracting your pecs and lats."
        ],
        "Barbell Rollout": [
            "Load a barbell with round plates, kneel on a mat behind it, and grip the bar slightly wider than shoulder-width.",
            "Tuck your pelvis slightly and brace your core as you roll the bar forward along the floor.",
            "Extend as far as you can without letting your lower back sag or arch.",
            "Pull the bar back toward your knees by contracting your abs and lats to return to the start."
        ],
        "Barbell Straddle Lift": [
            "Stand straddling a barbell lengthwise between your legs with feet slightly wider than hip-width.",
            "Squat down with a flat back and grip the bar with one hand in front and one hand behind you.",
            "Drive through your legs and hips to lift the bar smoothly to standing.",
            "Lower the bar back down under control, maintaining a neutral spine."
        ],
        "Bayesian Cable Curl": [
            "Set a single cable pulley to the lowest setting, face away from the machine, and hold the D-handle behind your hip.",
            "Step forward slightly so your arm is angled behind your torso, creating a deep bicep stretch.",
            "Keep your upper arm fixed behind you and curl the handle forward and upward.",
            "Lower the handle slowly back behind your body while maintaining tension."
        ],
        "Behind The Back Shrug": [
            "Stand upright holding a barbell behind your glutes with an overhand grip at shoulder-width.",
            "Keep your arms straight, core braced, and chest tall.",
            "Elevate your shoulders straight up toward your ears and squeeze your upper traps at the top.",
            "Lower the bar slowly under control back to the starting hang."
        ],
        "Behind The Neck Press": [
            "Sit or stand with a barbell resting lightly across your upper traps behind your head and grip wider than shoulder-width.",
            "Keep your core braced, chest lifted, and head neutral.",
            "Press the bar straight overhead until your arms are locked out.",
            "Lower the bar slowly behind your head to ear or upper-trap level without forcing shoulder range."
        ],
        "Bent Over Row (Barbell)": [
            "Stand with feet hip-width apart, grip a barbell just outside shoulder-width, and hinge at the hips until your torso is roughly 45 degrees.",
            "Keep your spine neutral and pull the bar smoothly toward your lower chest or upper abdomen.",
            "Squeeze your shoulder blades together at the top while keeping your elbows tucked at roughly 45 degrees.",
            "Lower the bar under control until your arms are fully extended without rounding your back."
        ],
        "Bent Over Row (Dumbbell)": [
            "Hold a dumbbell in each hand, hinge forward at the hips with a flat back, and let the weights hang beneath your shoulders.",
            "Brace your core and row both dumbbells up toward your hips by driving your elbows back.",
            "Pause briefly at the top while squeezing your lats and mid-back.",
            "Lower the dumbbells smoothly to full arm extension before starting the next rep."
        ],
        "Bicep Curl (Barbell)": [
            "Stand tall holding a barbell with an underhand grip at shoulder-width and elbows tucked at your sides.",
            "Brace your core and curl the bar upward toward your shoulders without swinging your hips.",
            "Squeeze your biceps hard at the top of the movement for a brief pause.",
            "Lower the bar slowly back to full arm extension."
        ],
        "Bicep Curl (Cable)": [
            "Attach a straight bar to a low cable pulley and stand facing the machine with an underhand grip.",
            "Keep your elbows pinned to your ribs and curl the bar up toward your chest.",
            "Hold the peak contraction briefly while keeping your wrists straight.",
            "Lower the bar under control without letting the weight stack touch."
        ],
        "Bicep Curl (Dumbbell)": [
            "Stand or sit holding a dumbbell in each hand at your sides with palms facing forward or inward.",
            "Keep your elbows close to your torso and curl the weights up toward your shoulders.",
            "Squeeze your biceps at the top without letting your elbows drift forward.",
            "Lower the dumbbells slowly to full extension."
        ],
        "Bicep Curl (Machine)": [
            "Adjust the seat so your upper arms rest comfortably on the angled pad and grip the handles.",
            "Keep your triceps pressed against the pad and curl the handles toward your shoulders.",
            "Pause briefly at peak contraction to squeeze your biceps.",
            "Lower the handles smoothly back to near-full extension without locking out hard."
        ],
        "Bicycle Crunch": [
            "Lie flat on your back with your fingertips lightly behind your ears and your legs lifted in a tabletop position.",
            "Curl your shoulder blades off the floor and rotate your right elbow toward your left knee while extending your right leg.",
            "Switch sides smoothly, bringing your left elbow toward your right knee as you extend your left leg.",
            "Continue alternating in a controlled pedaling rhythm without pulling on your neck."
        ],
        "Bird Dog": [
            "Start on all fours with your hands directly under your shoulders and your knees under your hips.",
            "Brace your core to keep your spine neutral, then simultaneously extend your right arm forward and left leg straight back.",
            "Pause for a second at full extension while keeping your hips and shoulders square to the floor.",
            "Return your hand and knee to the mat with control and repeat on the opposite side."
        ],
        "Board Press": [
            "Lie on a flat bench with a wooden board (or foam block) placed across your chest and grip the barbell slightly narrower than standard.",
            "Unrack the bar and lower it under control until it touches the board.",
            "Pause briefly on the board to eliminate momentum while keeping your triceps tight.",
            "Press the bar explosively back up to full lockout."
        ],
        "Bodyweight Tricep Extension": [
            "Place your hands shoulder-width apart on an elevated bar, bench, or TRX straps and step back into a straight plank.",
            "Keep your body rigid and bend your elbows to lower your forehead beneath your hands.",
            "Feel a deep stretch in your triceps at the bottom without letting your hips sag.",
            "Extend your elbows forcefully to press back to the starting plank."
        ],
        "Box Jumps": [
            "Stand facing a sturdy plyo box with feet shoulder-width apart and knees slightly bent.",
            "Swing your arms back as you dip into a quarter-squat, then explode upward onto the box.",
            "Land softly on the center of the box with both feet, absorbing the impact with bent knees.",
            "Stand tall to full hip extension, then step down carefully one foot at a time."
        ],
        "Box Squat (Barbell)": [
            "Set a sturdy box behind you at or just below parallel height and unrack a barbell across your upper back.",
            "Sit your hips further back than a regular squat until you sit gently onto the box without relaxing your core.",
            "Pause briefly on the box while keeping your shins vertical and back tight.",
            "Drive explosively upward through your heels and hips to return to standing."
        ],
        "Bradford Press": [
            "Stand or sit holding a barbell at upper-chest height with a shoulder-width grip.",
            "Press the bar just high enough to clear the top of your head and lower it softly behind your neck.",
            "Immediately press the bar back up over your head and return it to your front collarbone.",
            "Keep continuous tension on your delts by avoiding full lockouts between transitions."
        ],
        "Bulgarian Split Squat (Barbell)": [
            "Rest a barbell across your upper back, stand two feet ahead of a bench, and place your rear foot on the bench behind you.",
            "Keep your torso mostly upright to emphasize your quads and lower straight down.",
            "Descend until your front thigh is parallel to the floor and your back knee hovers above the mat.",
            "Push through your front foot to stand back up to the start."
        ],
        "Bulgarian Split Squat (Dumbbell)": [
            "Stand a couple of feet in front of a bench holding dumbbells at your sides and place the top of your back foot on the bench.",
            "Lean your torso slightly forward to bias the glutes and lower straight down until your back knee nears the floor.",
            "Keep your front knee tracking over your toes and front heel planted.",
            "Drive through your front foot and glute to stand back up to the starting position."
        ],
        "Burpees": [
            "Stand with feet shoulder-width apart, squat down, and place your hands on the floor in front of you.",
            "Kick or step your feet back into a high plank position and lower your chest to the floor if performing a push-up.",
            "Jump or step your feet back up toward your hands.",
            "Explode upward into a vertical jump with arms reaching overhead, landing softly into the next rep."
        ],
        "Cable Crossover": [
            "Set both cable pulleys above shoulder height, stand centered in a staggered stance, and grip both handles.",
            "Lean your torso slightly forward with a soft bend in your elbows.",
            "Sweep your arms downward and inward in a wide hugging arc until your hands meet in front of your lower chest.",
            "Squeeze your chest hard, then control your arms back to a wide stretch."
        ],
        "Cable Crunch": [
            "Attach a rope to a high pulley, kneel a couple of feet back, and hold the rope ends beside your temples.",
            "Keep your hips stationary and hinge at the spine to curl your elbows down toward your thighs.",
            "Exhale and hold the peak abdominal contraction at the bottom for a brief pause.",
            "Control the weight back up until your torso is upright without letting the stack rest."
        ],
        "Cable External Rotation": [
            "Set a cable pulley to elbow height, stand sideways to the machine, and hold the handle with your far arm bent at 90 degrees.",
            "Tuck a small towel or keep your elbow pinned firmly against your side.",
            "Rotate your forearm outward away from your body as far as comfortable.",
            "Return slowly to your abdomen while keeping your upper arm stationary."
        ],
        "Cable Glute Kickback": [
            "Attach an ankle cuff to a low cable pulley, face the machine, and hold the frame for balance.",
            "Keep a slight bend in your standing leg and brace your core so your lower back stays neutral.",
            "Kick the cuffed leg straight back and slightly upward by squeezing your glute.",
            "Pause briefly at the top without arching your lower back, then return slowly to the start."
        ],
        "Cable Hip Abduction": [
            "Attach an ankle strap to a low cable pulley and stand sideways to the machine with the cuffed leg farthest from the pulley.",
            "Hold the frame for support and keep your torso upright.",
            "Sweep your cuffed leg straight out to the side against the resistance.",
            "Lower your leg slowly back across in front of your standing leg without leaning your torso."
        ],
        "Cable Internal Rotation": [
            "Set a cable pulley to elbow height, stand sideways to the machine, and hold the handle with your near arm bent at 90 degrees.",
            "Pin your elbow firmly against your side.",
            "Rotate your forearm inward across your torso toward your stomach.",
            "Control the handle back outward slowly to the starting angle."
        ],
        "Cable Pull Through": [
            "Attach a rope to a low pulley, straddle the cable facing away from the machine, and step forward to create tension.",
            "Keep your arms straight between your legs and hinge your hips straight back with a flat spine.",
            "Feel a stretch in your hamstrings and glutes, then snap your hips forward explosively.",
            "Stand tall and squeeze your glutes hard at the top without hyperextending your lower back."
        ],
        "Cable Rope Curl": [
            "Attach a rope to a low cable pulley and hold both ends with a neutral (palms facing) grip.",
            "Keep your elbows pinned to your sides and curl the rope upward toward your shoulders.",
            "Slightly separate the rope ends at the top to maximize bicep and brachialis contraction.",
            "Lower the rope slowly back to the starting position under constant tension."
        ],
        "Cable Woodchopper": [
            "Set a cable pulley to shoulder or high height, stand sideways to the machine, and grip the handle with both hands.",
            "Keep your arms mostly straight and rotate your torso diagonally across your body toward the opposite hip.",
            "Pivot your back foot slightly and brace your core at the end of the twist.",
            "Reverse the rotation slowly to return to the starting side while resisting the cable pull."
        ],
        "Calf Raise (Leg Press)": [
            "Sit in a leg press machine and place only the balls of your feet near the bottom edge of the footplate.",
            "Keep your knees softly locked (not hyperextended) and release the safety catches.",
            "Lower the platform slowly by letting your heels drop toward your shins for a deep calf stretch.",
            "Press through the balls of your feet to extend your ankles as far as possible and squeeze your calves."
        ],
        "Calf Raise (Seated)": [
            "Sit at the seated calf raise machine with the balls of your feet on the footplate and the pad resting just above your knees.",
            "Release the safety latch and lower your heels slowly to feel a full stretch.",
            "Push through the balls of your feet to raise your heels as high as possible.",
            "Pause briefly at the top contraction, then lower under control."
        ],
        "Calf Raise (Standing)": [
            "Stand on a standing calf raise machine with your shoulders under the pads and the balls of your feet on the block.",
            "Keep your knees straight and lower your heels slowly below the platform for a full stretch.",
            "Drive upward onto your tiptoes as high as possible and hold the squeeze for a second.",
            "Lower your heels smoothly back to the stretched bottom position."
        ],
        "Captains Chair Leg Raise": [
            "Support your body on the captain's chair with your forearms resting on the pads and your back pressed against the backrest.",
            "Let your legs hang straight down with your shoulders depressed away from your ears.",
            "Curl your pelvis upward and raise your legs (or knees) until your thighs are at least parallel to the floor.",
            "Lower your legs slowly back to the hanging position without swinging."
        ],
        "Chest Dip": [
            "Support yourself on parallel dip bars with straight arms and lean your torso forward about 20–30 degrees.",
            "Bend your elbows and flare them slightly outward as you lower your body until your shoulders are below your elbows.",
            "Feel a strong stretch across your lower chest without letting your shoulders roll forward.",
            "Press back up to the top without fully snapping your elbows into hyperextension."
        ],
        "Chest Fly (Dumbbell)": [
            "Lie flat on a bench holding a pair of dumbbells above your chest with palms facing each other.",
            "Keep a slight, locked bend in your elbows and lower the weights out to your sides in a wide arc.",
            "Stop when your upper arms are roughly level with the bench and you feel a deep chest stretch.",
            "Squeeze your pecs to bring the dumbbells back together above your chest."
        ],
        "Chest Press (Machine)": [
            "Adjust the seat so the handles align with your mid-chest and sit with your back flat against the pad.",
            "Grip the handles, retract your shoulder blades, and press forward until your arms are nearly straight.",
            "Pause briefly at peak contraction to squeeze your chest.",
            "Return the handles slowly toward your chest without letting the weight stack touch."
        ],
        "Chest Supported Row (Dumbbell)": [
            "Set an incline bench to about 30–45 degrees, lie chest-down with feet planted, and hold a dumbbell in each hand.",
            "Let your arms hang straight down with your shoulders relaxed slightly forward.",
            "Pull the dumbbells up toward your hips, driving your elbows back and squeezing your shoulder blades together.",
            "Lower the weights slowly back to a full stretch at the bottom."
        ],
        "Chest Supported Row (Machine)": [
            "Adjust the seat height so the chest pad supports your upper torso and grip the handles with arms extended.",
            "Brace against the pad and pull the handles back toward your lower ribs.",
            "Squeeze your mid-back and lats at peak contraction without lifting your chest off the pad.",
            "Return the handles forward slowly until your arms are straight."
        ],
        "Chin-Up": [
            "Grip a pull-up bar with an underhand (supinated) grip at shoulder-width and hang with straight arms.",
            "Engage your lats and pull your body upward until your chin clears the bar.",
            "Keep your chest proud and elbows close to your sides at the top.",
            "Lower yourself smoothly under control back to a full dead hang."
        ],
        "Clamshell": [
            "Lie on your side with your hips and knees bent at roughly 45 degrees and your heels stacked together.",
            "Keep your feet touching and your pelvis completely still.",
            "Lift your top knee upward as far as possible by squeezing your outer glute.",
            "Lower your knee slowly back to the bottom without rolling your hips backward."
        ],
        "Clap Push Up": [
            "Start in a standard push-up position with hands under your shoulders and your core braced tight.",
            "Lower your chest rapidly under control toward the floor.",
            "Explode upward with maximum force so your hands leave the ground and clap briefly in front of your chest.",
            "Catch yourself with soft elbows and absorb the landing smoothly into the next rep."
        ],
        "Clean and Jerk": [
            "Stand over a barbell with feet hip-width apart, grip it just outside your shins, and set your back flat.",
            "Drive through your legs, extend your hips explosively, and pull yourself under the bar to catch it in a front rack squat, then stand.",
            "Dip slightly at the knees and drive upward forcefully to launch the bar overhead while splitting or squatting your feet.",
            "Lock out your arms overhead with ears between your biceps, bring your feet together, and lower the bar safely."
        ],
        "Close Grip Lat Pulldown": [
            "Attach a V-bar or narrow neutral handle to a lat pulldown station and secure your thighs under the pad.",
            "Lean back slightly and pull the handle down toward your upper chest while driving your elbows down.",
            "Squeeze your lats at the bottom without rounding your shoulders forward.",
            "Extend your arms slowly back overhead to achieve a full lat stretch."
        ],
        "Concentration Curl (Dumbbell)": [
            "Sit on the edge of a bench with your legs wide, hold a dumbbell in one hand, and brace that elbow against your inner thigh.",
            "Let the weight hang straight down with your palm facing forward.",
            "Curl the dumbbell up toward your shoulder using only your bicep while keeping your upper arm locked against your leg.",
            "Lower the dumbbell slowly back to a full stretch before switching arms."
        ],
        "Cross Body Cable Tricep Extension": [
            "Set a single cable pulley to head height without an attachment (or with a small ball/handle) and stand sideways.",
            "Reach across your chest to grip the cable with your far hand, elbow bent and tucked at your side.",
            "Extend your arm downward and slightly outward across your body until straight.",
            "Return slowly to the bent-elbow start while keeping your upper arm stationary."
        ],
        "Cross Body Hammer Curl": [
            "Stand holding a dumbbell in each hand at your sides with a neutral (palms-in) grip.",
            "Keep your elbow close to your side and curl one dumbbell diagonally across your chest toward the opposite shoulder.",
            "Squeeze your forearm and bicep at the top, then lower it slowly back to your side.",
            "Alternate arms smoothly without swinging your torso."
        ],
        "Crunch": [
            "Lie on your back with your knees bent, feet flat on the floor, and hands lightly behind your head or across your chest.",
            "Exhale and curl your upper back and shoulder blades off the floor by contracting your abs.",
            "Pause briefly at the top while keeping your chin tucked slightly and your lower back pressed into the mat.",
            "Lower your shoulders back down with control without relaxing completely between reps."
        ],
        "Cuban Press": [
            "Stand holding light dumbbells at your thighs with palms facing backward.",
            "Pull the dumbbells up into a high upright row until your upper arms are parallel to the floor and elbows are at 90 degrees.",
            "Externally rotate your shoulders to bring your forearms vertical, then press the weights overhead.",
            "Reverse the sequence—lower to 90 degrees, rotate forearms down, and lower to your thighs."
        ],
        "Curtsy Lunge (Dumbbell)": [
            "Stand tall holding a dumbbell in each hand at your sides with feet hip-width apart.",
            "Step your right foot diagonally behind your left leg while keeping your hips and chest facing forward.",
            "Lower down until your front thigh is parallel to the floor and your back knee hovers above the ground.",
            "Drive through your front heel to return to the standing starting position, then alternate or complete one side."
        ],
        "Cycling": [
            "Adjust the bike seat so your knee is slightly bent at the bottom of the pedal stroke.",
            "Place the balls of your feet squarely on the pedals and grip the handlebars comfortably.",
            "Pedal in smooth, circular strokes while keeping your shoulders relaxed and core lightly engaged.",
            "Adjust resistance and cadence to match your target heart-rate zone or distance goal."
        ],
        "Dead Bug": [
            "Lie on your back with your arms pointing straight toward the ceiling and your hips and knees bent at 90 degrees.",
            "Press your lower back firmly into the floor and brace your core.",
            "Slowly lower your right arm overhead and extend your left leg toward the floor without letting your back arch.",
            "Return both limbs to the center and repeat on the opposite arm and leg."
        ],
        "Dead Hang": [
            "Grip a pull-up bar with an overhand shoulder-width grip using your full fingers and thumb.",
            "Step off the support so your body hangs freely with straight arms.",
            "Keep your shoulders slightly engaged (or relaxed for a stretch) and your core lightly braced.",
            "Hold the hang steadily for the target duration without swinging."
        ],
        "Deadlift (Barbell)": [
            "Stand with feet hip-width apart and the barbell over mid-foot; hinge down to grip the bar just outside your shins.",
            "Flatten your back, brace your core, and pull the slack out of the bar.",
            "Drive through your feet to stand up tall, keeping the bar close to your legs until your hips lock out.",
            "Hinge at the hips and bend your knees to lower the bar under control back to the floor."
        ],
        "Deadlift (Dumbbell)": [
            "Stand with feet hip-width apart holding a dumbbell in each hand in front of your thighs or at your sides.",
            "Hinge at the hips and bend your knees slightly to lower the dumbbells along your shins with a flat back.",
            "Drive your hips forward and push through your heels to stand upright.",
            "Squeeze your glutes at the top without hyperextending your lower back."
        ],
        "Deadlift (Trap Bar)": [
            "Step inside a trap bar with feet hip-width apart and grip the side handles firmly.",
            "Drop your hips, lift your chest, and brace your core with a neutral spine.",
            "Push the floor away with your legs and extend your hips to stand straight up.",
            "Lower the bar back to the floor under control by hinging at the hips and bending your knees."
        ],
        "Decline Bench Press (Barbell)": [
            "Secure your legs on a decline bench, lie back, and grip the barbell slightly wider than shoulder-width.",
            "Unrack the bar over your lower chest with your shoulder blades pinched together.",
            "Lower the bar under control until it lightly touches your lower sternum.",
            "Press the bar back up to lockout while keeping your glutes and upper back anchored."
        ],
        "Decline Bench Press (Dumbbell)": [
            "Anchor your feet on a decline bench, lie back holding dumbbells at your chest, and press them above your lower pecs.",
            "Tuck your elbows slightly at roughly 45 degrees and lower the weights to the sides of your lower chest.",
            "Feel a stretch in your lower pecs at the bottom.",
            "Drive the dumbbells back up together without clanking them at the top."
        ],
        "Decline Chest Fly (Dumbbell)": [
            "Lock your legs on a decline bench and hold two dumbbells above your lower chest with palms facing each other.",
            "Maintain a slight bend in your elbows as you open your arms wide out to the sides.",
            "Lower until your elbows reach bench level and your chest feels a strong stretch.",
            "Bring the dumbbells back together in a smooth hugging arc above your chest."
        ],
        "Decline Chest Press (Machine)": [
            "Adjust the decline chest press machine seat so the handles align with your lower chest.",
            "Sit firmly against the backrest and grip the handles with your elbows slightly tucked.",
            "Press the handles forward and slightly downward until your arms are extended.",
            "Control the weight back toward your chest while keeping tension on your lower pecs."
        ],
        "Decline Crunch": [
            "Anchor your feet under the pads of a decline bench and lie back with hands across your chest or behind your ears.",
            "Brace your abs and curl your torso up toward your knees, rounding your upper spine.",
            "Hold the top contraction briefly without using momentum or pulling on your neck.",
            "Lower yourself back down slowly until your shoulder blades lightly touch the bench."
        ],
        "Decline Push Up": [
            "Place your feet elevated on a bench or box and position your hands on the floor slightly wider than shoulder-width.",
            "Brace your core and glutes so your body forms a straight line from heels to head.",
            "Lower your upper chest toward the floor with elbows angled at roughly 45 degrees.",
            "Press powerfully through your palms back to full arm extension."
        ],
        "Decline Tricep Extension (EZ Bar)": [
            "Secure your legs on a decline bench, lie back, and hold an EZ bar straight above your chest with a narrow grip.",
            "Angle your upper arms slightly backward and keep them fixed.",
            "Bend your elbows to lower the bar slowly behind your forehead.",
            "Extend your elbows to press the bar back up to the starting position."
        ],
        "Deficit Push Up": [
            "Place your hands on two sturdy blocks, parallettes, or weight plates wider than shoulder-width and step into a plank.",
            "Lower your chest deeper than a standard push-up between the elevated supports.",
            "Pause briefly at the bottom to maximize the stretch in your pecs and front delts.",
            "Drive your hands into the supports to press back to lockout."
        ],
        "Deficit Romanian Deadlift": [
            "Stand on a sturdy low platform or bumper plate with a barbell over mid-foot and feet hip-width apart.",
            "Hold the bar at hip level with knees softly bent and hinge your hips straight back.",
            "Lower the bar past mid-shin—deeper than a standard RDL—while keeping your spine flat.",
            "Drive your hips forward through your hamstrings and glutes to return to standing."
        ],
        "Diamond Push Up": [
            "Assume a high plank with your hands close together under your chest, thumbs and index fingers forming a diamond shape.",
            "Keep your core tight and body in a straight line.",
            "Lower your chest toward your hands while keeping your elbows tucked close to your sides.",
            "Press back up forcefully through your palms to full extension."
        ],
        "Diamond Push Up (Triceps)": [
            "Assume a high plank with your hands close together under your chest so your thumbs and index fingers form a diamond.",
            "Keep your elbows tucked tight against your ribs as you lower your chest toward your hands.",
            "Maintain a straight, braced body line throughout the descent.",
            "Press forcefully through your palms to lock out your triceps at the top."
        ],
        "Donkey Calf Raise": [
            "Position yourself on the donkey calf raise machine with your hips under the pad, torso bent at 90 degrees, and balls of your feet on the block.",
            "Hold the front handles for stability and keep your knees nearly straight.",
            "Lower your heels slowly to stretch your calves completely.",
            "Press through the balls of your feet to raise your heels high and pause at the top."
        ],
        "Donkey Kick": [
            "Start on all fours with your hands under your shoulders, knees under your hips, and core braced.",
            "Keep your knee bent at 90 degrees and drive one heel straight up toward the ceiling.",
            "Squeeze your glute hard at the top while keeping your lower back flat and hips square.",
            "Lower your knee smoothly back toward the floor without touching down until the set is done."
        ],
        "Drag Curl (Barbell)": [
            "Stand holding a barbell with an underhand grip at shoulder-width.",
            "Instead of curling in an arc, pull your elbows straight back so the bar drags lightly up along your torso.",
            "Lift until the bar reaches your lower chest or upper abs and squeeze your biceps.",
            "Lower the bar straight down along your body back to the start."
        ],
        "Drag Curl (Smith Machine)": [
            "Stand in a Smith machine holding the bar with an underhand, shoulder-width grip.",
            "Unrack the bar and pull your elbows backward to glide the bar straight up along your torso.",
            "Squeeze your biceps at the top when the bar reaches your upper abdomen.",
            "Lower the bar smoothly down the guide rails back to straight arms."
        ],
        "Dragon Flag": [
            "Lie on a flat bench and grip the edges behind your head firmly with both hands.",
            "Brace your entire core and glutes, then lift your legs and torso off the bench until only your upper back contacts the pad.",
            "Keep your body in a rigid straight line from shoulders to toes as you slowly lower toward the bench.",
            "Stop just above the bench without letting your lower back arch, then drive back up or reset."
        ],
        "Dumbbell Clean and Press": [
            "Stand with feet shoulder-width apart holding dumbbells at your sides or hanging between your legs.",
            "Hinge slightly, then drive through your hips and knees to pull and flip the dumbbells up to your shoulders.",
            "Brace your core and press both dumbbells straight overhead to full lockout.",
            "Lower the weights back to your shoulders and then to your sides under control."
        ],
        "Dumbbell Overhead French Press": [
            "Sit upright on a bench with back support and hold one dumbbell overhead with both hands cupped under the top plate.",
            "Keep your elbows pointing forward and tucked close to your head.",
            "Bend your elbows to lower the dumbbell slowly behind your head until you feel a deep tricep stretch.",
            "Extend your elbows smoothly to press the dumbbell back overhead."
        ],
        "Dumbbell Pullover": [
            "Lie flat (or perpendicular across a bench) holding one dumbbell overhead with both hands cupped under the top plate.",
            "Keep a slight bend in your elbows and lower the dumbbell slowly in an arc behind your head.",
            "Stop when your upper arms align with your torso and you feel a deep stretch in your chest and lats.",
            "Pull the dumbbell back over your chest by squeezing your pecs."
        ],
        "Dumbbell Side Bend": [
            "Stand tall holding a dumbbell in one hand at your side with your opposite hand behind your head or on your hip.",
            "Keep your hips square and bend your torso directly sideways toward the weighted hand.",
            "Contract your opposite obliques to pull your torso back upright and slightly past vertical.",
            "Complete all reps on one side with strict side-to-side motion before switching hands."
        ],
        "Dumbbell Snatch": [
            "Stand with feet shoulder-width apart and a single dumbbell on the floor between your feet.",
            "Hinge down with a flat back to grip the dumbbell, then drive explosively through your hips and legs.",
            "Pull the dumbbell straight up close to your body and punch it overhead in one fluid motion.",
            "Lock out overhead with a braced core, then lower the weight safely to the shoulder and floor."
        ],
        "EZ Bar Bicep Curl": [
            "Stand upright holding an EZ curl bar on the angled outer grips with your palms angled slightly inward.",
            "Pin your elbows to your sides and curl the bar up toward your chest.",
            "Pause briefly at the top to squeeze your biceps without leaning backward.",
            "Lower the bar slowly to full arm extension."
        ],
        "Elliptical": [
            "Step onto the elliptical pedals and grip either the moving handles or stationary center rails.",
            "Stand tall with your chest lifted and feet flat on the pedals.",
            "Drive smoothly through your heels and push/pull the handles in a coordinated rhythm.",
            "Maintain a steady cadence and adjust resistance or incline for the target duration."
        ],
        "Face Pull (Cable)": [
            "Attach a rope to a cable pulley at upper-chest or eye height and grip both ends with thumbs pointing back.",
            "Step back into a staggered stance with arms extended forward.",
            "Pull the rope toward your forehead while flaring your elbows out and externally rotating your shoulders.",
            "Pause briefly with your rear delts and upper back squeezed, then return slowly to the start."
        ],
        "Farmers Walk": [
            "Stand between a pair of heavy dumbbells, squat down with a flat back, and lift them cleanly to your sides.",
            "Stand tall with your shoulders pulled back, chest proud, and core braced.",
            "Walk forward with brisk, controlled steps while keeping the weights from swinging against your legs.",
            "Maintain an upright posture for the target distance or time before setting the weights down with control."
        ],
        "Fire Hydrant": [
            "Get on all fours with your wrists under your shoulders and knees under your hips.",
            "Brace your core to keep your torso and pelvis stable.",
            "Lift one bent knee straight out to the side until your thigh is parallel to the floor.",
            "Pause briefly at the top, then lower your knee slowly back to the starting position."
        ],
        "Floor Press (Barbell)": [
            "Lie flat on the floor inside a power rack with knees bent or legs straight, and grip the barbell wider than shoulder-width.",
            "Unrack the bar over your chest with your shoulder blades tucked beneath you.",
            "Lower the bar under control until the backs of your upper arms gently touch the floor.",
            "Pause briefly to eliminate bounce, then press the bar back up to lockout."
        ],
        "Floor Press (Dumbbell)": [
            "Lie on the floor with knees bent and hold a pair of dumbbells directly above your chest.",
            "Lower both weights under control at a 45-degree elbow angle until your triceps touch the floor.",
            "Pause for a split second with your upper arms resting lightly on the mat.",
            "Press the dumbbells back up to full extension."
        ],
        "Floor Tricep Extension (Dumbbell)": [
            "Lie flat on the floor with knees bent and hold a pair of dumbbells straight above your shoulders with palms facing each other.",
            "Keep your upper arms vertical and bend your elbows to lower the weights beside your ears.",
            "Lightly tap the backs of the dumbbells on the floor behind your head.",
            "Extend your elbows to press the dumbbells back to vertical."
        ],
        "Flutter Kicks": [
            "Lie flat on your back with your legs extended, hands under your glutes or at your sides, and lower back pressed to the floor.",
            "Lift both heels a few inches off the ground and brace your core.",
            "Alternate kicking your legs up and down in small, rapid, controlled arcs.",
            "Keep your knees mostly straight and breathe steadily throughout the timed set."
        ],
        "Forward Lunge (Dumbbell)": [
            "Stand tall holding a dumbbell in each hand at your sides with feet hip-width apart.",
            "Take a controlled step forward with one leg and lower both knees toward 90-degree angles.",
            "Keep your front knee aligned over your mid-foot and your torso upright.",
            "Push forcefully off your front foot to step back to the starting position."
        ],
        "Frog Pumps": [
            "Lie on your back with the soles of your feet pressed together and your knees falling open like a butterfly.",
            "Pull your heels close to your glutes and tuck your chin slightly forward.",
            "Drive through the outer edges of your feet to bridge your hips upward, squeezing your glutes hard at the top.",
            "Lower your hips slowly back to the floor and repeat."
        ],
        "Front Raise (Barbell)": [
            "Stand tall holding a barbell in front of your thighs with an overhand, shoulder-width grip.",
            "Keep your arms straight (soft elbow bend) and brace your core to avoid swinging.",
            "Raise the bar smoothly in front of you until it reaches shoulder height.",
            "Lower the bar slowly back to your thighs under control."
        ],
        "Front Raise (Cable)": [
            "Attach a straight bar or rope to a low pulley, face away from the machine with the cable running between your legs.",
            "Hold the handle in front of your thighs with arms extended.",
            "Raise your arms straight forward until your hands reach shoulder level.",
            "Lower the handle slowly back down while maintaining tension."
        ],
        "Front Raise (Dumbbell)": [
            "Stand holding a pair of dumbbells in front of your thighs with palms facing your body.",
            "Keep a slight bend in your elbows and raise one or both dumbbells straight forward to shoulder height.",
            "Pause briefly at the top without leaning backward.",
            "Lower the weights smoothly back to the starting position."
        ],
        "Front Raise (Plate)": [
            "Stand upright holding a weight plate by its sides at 3 and 9 o'clock in front of your thighs.",
            "Brace your core and keep your shoulders depressed away from your ears.",
            "Raise the plate straight out in front of you until it reaches eye or shoulder level.",
            "Lower the plate slowly back down with control."
        ],
        "Front Squat (Barbell)": [
            "Rack a barbell across your front delts with elbows held high (clean grip or cross-arm grip) and feet shoulder-width apart.",
            "Brace your core and keep your torso as vertical as possible as you squat straight down.",
            "Descend to full depth while keeping your elbows lifted so the bar doesn't roll forward.",
            "Drive through your feet and lead with your elbows to stand back up."
        ],
        "Glute Bridge (Barbell)": [
            "Sit on the floor with knees bent, roll a padded barbell over your thighs into your hip crease, and lie back flat.",
            "Plant your feet hip-width apart and hold the bar steady with both hands.",
            "Drive through your heels to lift your hips until your body forms a straight line from knees to shoulders.",
            "Squeeze your glutes hard at the top for a second, then lower the bar slowly to the floor."
        ],
        "Glute Bridge (Bodyweight)": [
            "Lie on your back with your knees bent, feet flat on the floor hip-width apart, and arms at your sides.",
            "Brace your core and drive through your heels to lift your hips toward the ceiling.",
            "Squeeze your glutes at the top until your torso and thighs align without arching your lower back.",
            "Lower your hips slowly back to the floor with control."
        ],
        "Glute Ham Raise": [
            "Adjust the GHD machine so your knees sit just behind the pad and your feet are firmly braced against the footplate.",
            "Start upright with your torso vertical and core braced.",
            "Lower your torso forward slowly under control until your body is horizontal.",
            "Curl your body back up by contracting your hamstrings and glutes until you return upright."
        ],
        "Goblet Squat (Dumbbell)": [
            "Hold one dumbbell vertically against your chest with both hands cupped under the top head.",
            "Stand with feet slightly wider than shoulder-width and toes turned slightly out.",
            "Squat down between your knees with your torso upright until your elbows touch the insides of your thighs.",
            "Drive through your feet to stand tall and squeeze your quads and glutes."
        ],
        "Goblet Squat (Kettlebell)": [
            "Hold a kettlebell by the horns tightly against your upper chest with elbows tucked down.",
            "Sit your hips down between your heels while keeping your chest lifted and back flat.",
            "Pause briefly at the bottom of the squat with knees pushed gently outward.",
            "Push through your whole foot to stand back up cleanly."
        ],
        "Good Morning (Barbell)": [
            "Position a barbell across your upper back as for a squat and stand with feet shoulder-width apart.",
            "Keep a slight bend in your knees, brace your core, and hinge forward at the hips.",
            "Lower your torso until it is nearly parallel to the floor while keeping your spine completely neutral.",
            "Drive your hips forward by contracting your hamstrings and glutes to return upright."
        ],
        "Guillotine Press": [
            "Lie on a flat bench and grip a barbell with a wide grip, unracking it directly over your upper chest.",
            "Flare your elbows out wider than a standard bench press and lower the bar slowly toward your upper chest/neck line.",
            "Use a controlled, lighter weight and stop just shy of touching your upper chest.",
            "Press the bar straight back up while keeping your upper pecs engaged."
        ],
        "Hang Clean": [
            "Hold a barbell at mid-thigh (hang position) with feet hip-width apart and a clean grip.",
            "Hinge your hips back slightly while keeping your chest tall and bar close to your thighs.",
            "Extend your hips, knees, and ankles explosively, shrug, and pull under the bar to catch it in a front rack.",
            "Stand up tall with elbows high, then lower the bar back to your thighs."
        ],
        "Hang Snatch": [
            "Hold a barbell with a wide snatch grip at mid-thigh, knees slightly bent, and torso hinged slightly forward.",
            "Drive forcefully through your legs and hips to accelerate the bar upward close to your torso.",
            "Pull yourself quickly beneath the bar, catching it overhead with locked arms in a partial or full squat.",
            "Stand up to full extension with the bar balanced overhead before lowering."
        ],
        "Hanging Knee Raise": [
            "Hang from a pull-up bar with an overhand grip slightly wider than shoulder-width and legs straight.",
            "Engage your lats and abs to stop any body swing, then tuck your knees up toward your chest.",
            "Curl your pelvis slightly upward at the top to maximize lower-ab engagement.",
            "Lower your knees slowly back to a full dead hang with control."
        ],
        "Hanging Leg Raise": [
            "Hang from a pull-up bar with straight arms and your shoulders actively engaged.",
            "Keep your legs straight and raise them smoothly in front of you until they reach horizontal or higher.",
            "Pause briefly at the top while curling your pelvis upward without swinging your torso.",
            "Lower your legs under control back to the starting hang."
        ],
        "Hanging Windshield Wiper": [
            "Hang from a pull-up bar and raise your legs up until your shins are near the bar (or knees bent at 90 degrees).",
            "Brace your core and rotate your legs smoothly to the left side in a wide arc.",
            "Sweep your legs back through the center and over to the right side.",
            "Keep your upper body stable and shoulders engaged throughout each side-to-side sweep."
        ],
        "High Cable Curl": [
            "Stand centered between two high cable pulleys and grip a D-handle in each hand with arms extended out to the sides.",
            "Keep your upper arms parallel to the floor and palms facing up.",
            "Curl both hands inward toward your ears as if hitting a double-biceps pose.",
            "Extend your arms slowly back out to the sides while maintaining tension."
        ],
        "Hip Abduction (Machine)": [
            "Sit in the hip abduction machine with your back flat against the pad and outer knees pressed against the lever pads.",
            "Grip the side handles and brace your core.",
            "Push your legs outward as wide as possible by contracting your outer glutes.",
            "Pause briefly at peak contraction, then return your knees slowly together."
        ],
        "Hip Adduction (Machine)": [
            "Sit in the hip adduction machine with your inner thighs pressed against the padded levers.",
            "Set the starting range wide enough for a comfortable inner-thigh stretch.",
            "Squeeze your inner thighs (adductors) together smoothly until the pads meet.",
            "Control the pads back outward slowly without letting the weight stack slam."
        ],
        "Hip Thrust (Barbell)": [
            "Sit on the floor with your upper back braced against a bench and a padded barbell resting across your hip crease.",
            "Plant your feet flat so your shins are vertical at the top of the lift.",
            "Drive through your heels and thrust your hips upward until your torso is parallel to the floor.",
            "Squeeze your glutes hard at the top with your chin tucked, then lower your hips under control."
        ],
        "Hip Thrust (Dumbbell)": [
            "Rest your upper back against a bench, place a heavy dumbbell across your hips, and plant your feet hip-width apart.",
            "Hold the dumbbell steady with both hands and keep your ribs tucked down.",
            "Drive through your heels to lift your hips until your thighs and torso form a straight tabletop.",
            "Pause and squeeze your glutes at the top, then lower your hips slowly."
        ],
        "Hip Thrust (Machine)": [
            "Sit in the hip thrust machine, position your upper back against the pad, and secure the lap belt or pad across your hips.",
            "Place your feet flat on the platform at hip-width.",
            "Drive through your heels to extend your hips fully upward and squeeze your glutes.",
            "Lower your hips smoothly under control without losing tension."
        ],
        "Hollow Body Hold": [
            "Lie on your back with your arms extended overhead and your legs straight together.",
            "Press your lower back firmly into the floor and lift your shoulder blades and heels a few inches off the ground.",
            "Tuck your ribs down toward your pelvis and hold this curved banana-like shape.",
            "Maintain steady, shallow breaths while keeping your lower back glued to the mat for the full duration."
        ],
        "Horizontal Leg Press": [
            "Sit in the horizontal leg press machine with your back flat against the pad and feet shoulder-width apart on the plate.",
            "Adjust the seat so your knees start bent at roughly 90 degrees.",
            "Push through your heels and mid-foot to extend your legs until just short of locking your knees.",
            "Bend your knees slowly to return the sled back to the starting position."
        ],
        "Incline Bench Press (Barbell)": [
            "Set an adjustable bench to 30–45 degrees, lie back with feet planted, and grip the barbell wider than shoulder-width.",
            "Unrack the bar over your upper chest with your shoulder blades retracted.",
            "Lower the bar under control until it lightly touches your upper chest below the collarbone.",
            "Drive the bar back up to lockout while keeping your upper back pressed into the bench."
        ],
        "Incline Bench Press (Dumbbell)": [
            "Sit on a 30–45 degree incline bench holding a dumbbell in each hand at shoulder height.",
            "Press the dumbbells upward until they nearly meet above your upper chest.",
            "Lower the weights slowly with elbows tucked at roughly 45 degrees until you feel a stretch in your upper pecs.",
            "Drive back up smoothly without bouncing at the bottom."
        ],
        "Incline Bicep Curl (Dumbbell)": [
            "Set an incline bench to 45–60 degrees, sit back with your shoulders against the pad, and let your arms hang straight down.",
            "Keep your upper arms vertical behind your torso and curl the dumbbells up toward your shoulders.",
            "Squeeze your biceps at the top without swinging your elbows forward.",
            "Lower the weights slowly all the way back to a deep stretch."
        ],
        "Incline Chest Fly (Dumbbell)": [
            "Lie on a 30–45 degree incline bench holding dumbbells above your upper chest with palms facing inward.",
            "Keep a slight bend in your elbows and open your arms out wide to the sides.",
            "Lower until your upper arms are roughly parallel to the floor and your upper chest stretches.",
            "Squeeze your pecs to bring the dumbbells back together in a wide arc."
        ],
        "Incline Chest Press (Machine)": [
            "Adjust the seat of the incline press machine so the handles align with your upper chest.",
            "Grip the handles, keep your shoulders pinned back against the pad, and press upward and forward.",
            "Hold the peak contraction briefly at the top without locking your elbows harshly.",
            "Lower the handles slowly back to the starting stretch."
        ],
        "Incline Lateral Raise (Dumbbell)": [
            "Sit sideways on a steep incline bench (or lie sideways at 45–60 degrees) holding a dumbbell in your top hand.",
            "Let your arm hang in front of your hip with a slight elbow bend.",
            "Raise the dumbbell out to the side in an arc until your arm is parallel to the floor.",
            "Lower the weight slowly back across your front to keep constant tension on the side delt."
        ],
        "Incline Push Up": [
            "Place your hands slightly wider than shoulder-width on a sturdy bench or elevated box and step your feet back.",
            "Keep your body in a straight line with your core and glutes braced.",
            "Lower your chest smoothly toward the edge of the bench with elbows angled back at 45 degrees.",
            "Press back up to straight arms."
        ],
        "Incline Tricep Extension (EZ Bar)": [
            "Lie back on a 30–45 degree incline bench holding an EZ bar overhead with a narrow grip.",
            "Angle your upper arms slightly back so tension stays on your triceps.",
            "Bend your elbows to lower the bar smoothly behind the top of your head.",
            "Press the bar back up to full elbow extension."
        ],
        "Inverted Row": [
            "Set a barbell in a rack at waist height, lie underneath it, and grip the bar slightly wider than shoulder-width.",
            "Extend your legs with heels on the floor so your body forms a straight line.",
            "Pull your chest up toward the bar by squeezing your shoulder blades together and driving your elbows back.",
            "Lower your body slowly back to straight arms without letting your hips sag."
        ],
        "JM Press": [
            "Lie on a flat bench and grip a barbell at shoulder-width.",
            "Lower the bar toward your chin/upper chest by bending your elbows forward and keeping them tucked at 45 degrees.",
            "Stop a few inches above your chest with your forearms vertical and triceps stretched.",
            "Drive the bar back up to lockout by extending your elbows and pressing through your triceps."
        ],
        "Jefferson Squat": [
            "Straddle a barbell lengthwise on the floor with your feet wider than shoulder-width and toes angled slightly out.",
            "Squat down with a tall chest and grip the bar with one hand in front and one hand behind your torso.",
            "Drive through your legs to stand straight up while keeping your torso centered.",
            "Squat back down under control to touch or hover the bar near the floor."
        ],
        "Jump Rope": [
            "Hold the rope handles lightly at hip height with your elbows tucked close to your sides.",
            "Use small wrist rotations—not big arm swings—to turn the rope smoothly.",
            "Jump just high enough off the balls of your feet to clear the rope with soft knees.",
            "Keep an upright posture and steady breathing rhythm throughout the set."
        ],
        "Jump Squat": [
            "Stand with feet shoulder-width apart and brace your core.",
            "Lower quickly into a half or parallel squat while swinging your arms back.",
            "Explode straight upward into a maximal vertical jump.",
            "Land softly on the balls of your feet and absorb the impact smoothly into the next squat."
        ],
        "Jumping Jacks": [
            "Stand upright with your feet together and your arms resting at your sides.",
            "Jump your feet out wider than shoulder-width while simultaneously swinging your arms overhead.",
            "Land softly on the balls of your feet with knees slightly bent.",
            "Jump your feet back together and lower your arms to your sides in a continuous rhythm."
        ],
        "Kettlebell Bicep Curl": [
            "Stand tall holding a kettlebell in each hand (or one bell by the horns) with arms at your sides.",
            "Keep your elbows tucked in and curl the kettlebells smoothly toward your shoulders.",
            "Control the off-center weight of the bell at the top without letting your wrists bend back.",
            "Lower the kettlebells slowly back to full arm extension."
        ],
        "Kettlebell Chest Fly": [
            "Lie on a flat bench holding two light kettlebells above your chest with palms facing inward and bells resting against your forearms.",
            "Maintain a soft bend in your elbows and lower both arms out wide to the sides.",
            "Pause briefly at chest level to feel the stretch across your pecs.",
            "Squeeze your chest to sweep the kettlebells back together overhead."
        ],
        "Kettlebell Clean and Press": [
            "Stand over a kettlebell, hike it back slightly, and drive your hips forward to clean the bell smoothly into the rack position at your chest.",
            "Keep your wrist straight, elbow tucked to your ribs, and core braced.",
            "Press the kettlebell straight overhead until your bicep aligns with your ear.",
            "Pull the bell back down to the rack position before hiking into the next rep."
        ],
        "Kettlebell Deadlift": [
            "Stand with feet hip-width apart and a heavy kettlebell placed directly between your ankles.",
            "Hinge your hips back, keep your back flat, and grip the handle with both hands.",
            "Brace your lats and drive through your feet to stand up tall.",
            "Hinge at the hips to lower the kettlebell cleanly back between your feet."
        ],
        "Kettlebell Floor Press": [
            "Lie on the floor with knees bent and hold a kettlebell in each hand with the bells resting on the backs of your forearms.",
            "Lower your upper arms smoothly at a 45-degree angle until your triceps touch the floor.",
            "Pause briefly at the bottom while keeping your wrists straight.",
            "Press the kettlebells back up over your chest."
        ],
        "Kettlebell Front Squat": [
            "Clean two kettlebells into the front rack position against your chest with wrists straight and elbows tucked.",
            "Stand with feet shoulder-width apart and brace your abs.",
            "Squat down smoothly until your thighs are at least parallel to the floor.",
            "Drive through your feet to stand back up while keeping the kettlebells steady."
        ],
        "Kettlebell Goblet Carry": [
            "Hold a kettlebell by the horns or sides of the bell tightly against your upper chest with elbows tucked down.",
            "Stand tall with your ribcage stacked over your pelvis and core braced.",
            "Walk forward with smooth, controlled steps while keeping your torso upright.",
            "Maintain steady breathing and posture for the entire duration or distance."
        ],
        "Kettlebell Halo": [
            "Stand tall holding a kettlebell upside down by the horns in front of your chest.",
            "Keep your core braced and your ribs down so your lower back stays neutral.",
            "Circle the kettlebell slowly around the back of your head in one direction, brushing close to your ears.",
            "Return to your chest and reverse the circle in the opposite direction."
        ],
        "Kettlebell High Pull": [
            "Stand with feet wider than shoulder-width and a kettlebell between your feet.",
            "Hinge at the hips and drive upward explosively as if starting a swing.",
            "As the bell rises to chest height, pull your elbow back to bring the kettlebell toward your shoulder.",
            "Punch the bell back out and guide it down between your legs into the next hip hinge."
        ],
        "Kettlebell Hip Thrust": [
            "Brace your upper back against a bench and position a kettlebell flat across your hip crease.",
            "Hold the kettlebell steady with both hands and plant your feet hip-width apart.",
            "Push through your heels to drive your hips up until your torso is horizontal.",
            "Squeeze your glutes at peak extension, then lower your hips slowly back down."
        ],
        "Kettlebell Overhead Press": [
            "Clean a kettlebell to the rack position with the bell resting against your forearm and your wrist straight.",
            "Squeeze your glutes and brace your core.",
            "Press the kettlebell straight overhead until your arm is locked out and your bicep aligns with your ear.",
            "Pull the kettlebell slowly back down into the rack position."
        ],
        "Kettlebell Overhead Tricep Extension": [
            "Stand or sit tall holding one kettlebell overhead by the sides of the handle (horns).",
            "Keep your core braced and elbows pointing forward.",
            "Lower the kettlebell slowly behind your head by bending only at the elbows.",
            "Extend your arms back up to full lockout overhead."
        ],
        "Kettlebell Snatch": [
            "Swing a kettlebell back between your legs and drive your hips forward explosively.",
            "Pull the bell upward close to your body and punch your hand straight through the handle at the top.",
            "Catch the kettlebell softly overhead with your arm locked out and wrist straight.",
            "Flip the bell forward over your wrist and guide it back between your legs into the next rep."
        ],
        "Kettlebell Swing": [
            "Stand with feet wider than shoulder-width and a kettlebell on the floor slightly in front of you.",
            "Hinge at the hips to grip the handle, hike the bell back between your thighs, and snap your hips forward explosively.",
            "Let the momentum float the kettlebell to chest height with straight arms and a braced core.",
            "Hinge at the hips as the bell drops back down between your legs into the next rep."
        ],
        "Kroc Row": [
            "Place one hand on a bench or rack for support and hold a heavy dumbbell in the opposite hand.",
            "Set your back flat and pull the dumbbell explosively toward your hip with slight controlled torso rotation.",
            "Allow a full stretch at the bottom of each rep to maximize lat and upper-back recruitment.",
            "Complete high-rep sets on one arm with controlled power before switching sides."
        ],
        "L-Sit": [
            "Sit between parallel bars or on parallettes and place your palms firmly beside your hips.",
            "Depress your shoulders and press down to lift your hips and legs off the ground.",
            "Extend your legs straight out in front of you at a 90-degree angle to your torso.",
            "Hold the position with locked elbows, pointed toes, and a braced core for the target time."
        ],
        "Landmine 180": [
            "Wedge one end of a barbell into a landmine attachment and hold the loaded end with both hands at chest height.",
            "Stand with feet wider than shoulder-width, core braced, and arms extended slightly in front of you.",
            "Lower the bar in an arc toward one hip while rotating your torso and pivoting your back foot.",
            "Drive through your core and hips to swing the bar up and across to the opposite hip."
        ],
        "Landmine Shoulder Press": [
            "Kneel or stand in a staggered stance holding the loaded end of a landmine barbell at one shoulder.",
            "Brace your core and keep your elbow slightly tucked in front of your torso.",
            "Press the bar upward and forward along its natural arc until your arm is fully extended.",
            "Lower the bar slowly back to shoulder height with control."
        ],
        "Lat Pulldown (Cable)": [
            "Sit at the lat pulldown machine with thighs locked under the pads and grip the bar wider than shoulder-width.",
            "Lean back slightly, depress your shoulders, and pull the bar down to your upper chest.",
            "Focus on driving your elbows down toward your sides and squeezing your lats.",
            "Control the bar back up until your arms are fully extended and your lats stretch."
        ],
        "Lateral Raise (Cable)": [
            "Set a cable pulley to the lowest setting, stand sideways, and grip the handle with your far hand across your front.",
            "Keep a slight bend in your elbow and your torso upright.",
            "Sweep your arm out to the side until it reaches shoulder height.",
            "Lower the handle slowly back in front of your thigh under constant tension."
        ],
        "Lateral Raise (Dumbbell)": [
            "Stand tall holding a dumbbell in each hand at your sides with a slight bend in your elbows.",
            "Lead with your elbows and raise both arms out to your sides until they are parallel to the floor.",
            "Pause briefly at the top without shrugging your traps upward.",
            "Lower the dumbbells slowly back to your sides."
        ],
        "Lateral Raise (Machine)": [
            "Adjust the seat so your shoulders align with the machine's pivot and rest your forearms against the pads.",
            "Keep your back pressed against the seat and your chest up.",
            "Lift your elbows out to the sides until your upper arms are parallel to the floor.",
            "Lower the pads slowly back down without letting the weight stack rest."
        ],
        "Leg Extension (Machine)": [
            "Sit in the leg extension machine with your back against the pad and the roller resting just above your ankles.",
            "Align your knees with the machine's pivot point and grip the side handles.",
            "Extend your knees smoothly until your legs are straight and squeeze your quads hard at the top.",
            "Lower the weight slowly back down without letting the stack slam."
        ],
        "Leg Press (Machine)": [
            "Sit in the angled leg press machine with your back and hips flat against the pad and feet shoulder-width apart on the sled.",
            "Press up to release the safety stops.",
            "Lower the sled slowly until your knees reach roughly 90 degrees without letting your lower back curl off the pad.",
            "Drive through your feet to press the sled back up without locking out your knees harshly."
        ],
        "Low Cable Crossover": [
            "Set both cable pulleys to the lowest position, stand centered in a staggered stance, and grip the handles with palms up.",
            "Keep a slight bend in your elbows and sweep your hands upward and inward in an arc.",
            "Bring your hands together in front of your upper chest/chin level and squeeze your upper pecs.",
            "Lower your arms slowly back down and out to the sides."
        ],
        "Lu Raise": [
            "Stand holding light dumbbells at your sides with palms facing inward and elbows nearly straight.",
            "Raise your arms out to the sides to shoulder height, then rotate your palms up and continue raising them overhead until the weights touch.",
            "Keep your core braced and avoid arching your lower back at the top.",
            "Reverse the wide arc smoothly all the way back down to your sides."
        ],
        "Lying Leg Curl (Machine)": [
            "Lie face down on the leg curl machine with your knees just off the edge of the bench and the roller pad behind your ankles.",
            "Grip the front handles and press your hips lightly into the bench.",
            "Curl your heels smoothly up toward your glutes by contracting your hamstrings.",
            "Lower the weight slowly back to straight legs without letting the stack slam."
        ],
        "Meadows Row": [
            "Load one end of a barbell in a landmine attachment and stand perpendicular to the end of the bar.",
            "Hinge at the hips, rest your free forearm on your front thigh, and grip the thick collar of the bar with an overhand grip.",
            "Pull the bar up toward your hip, driving your elbow high and back.",
            "Lower the weight smoothly to a full lat stretch before repeating."
        ],
        "Middle Cable Fly": [
            "Set both cable pulleys to chest height and stand centered with one foot forward for stability.",
            "Hold the handles out to your sides with a slight elbow bend and your chest lifted.",
            "Bring your hands together directly in front of your mid-chest in a wide hugging motion.",
            "Control the handles back out until you feel a comfortable stretch across your pecs."
        ],
        "Mountain Climbers": [
            "Start in a high plank position with your wrists under your shoulders and your body in a straight line.",
            "Brace your core and drive your right knee forward toward your chest.",
            "Quickly switch legs, extending your right leg back as you drive your left knee forward.",
            "Maintain a steady, brisk pace while keeping your hips level and shoulders stacked over your hands."
        ],
        "Neutral Grip Pull-Up": [
            "Grab parallel pull-up handles with palms facing each other and hang with straight arms.",
            "Engage your shoulder blades downward and pull your chest up toward the handles.",
            "Keep your core tight and avoid swinging your legs at the top.",
            "Lower yourself slowly to a full hang before the next repetition."
        ],
        "Nordic Hamstring Curl": [
            "Kneel on a padded surface with your ankles anchored securely under a pad or held by a partner.",
            "Keep your body in a straight line from knees to head with glutes and abs braced.",
            "Lower your torso forward as slowly as possible using your hamstrings to resist gravity.",
            "Catch yourself gently with your hands at the bottom and push lightly to assist your hamstrings back up."
        ],
        "Overhead Press (Barbell)": [
            "Stand with feet shoulder-width apart and hold a barbell across your front delts just outside shoulder-width.",
            "Brace your abs and glutes tightly, tuck your chin slightly back, and press the bar straight overhead.",
            "Push your head slightly forward once the bar clears your forehead and lock out with the bar over mid-foot.",
            "Lower the bar smoothly back to your upper chest."
        ],
        "Overhead Squat (Barbell)": [
            "Hold a barbell overhead with a wide snatch grip, locked elbows, and active shoulders.",
            "Keep your gaze forward and push your knees out as you descend into a deep squat.",
            "Maintain the bar directly over the center of your feet throughout the descent.",
            "Drive through your heels to stand back up while keeping the bar locked overhead."
        ],
        "Overhead Tricep Extension (Barbell)": [
            "Stand or sit holding a barbell or EZ bar overhead with a narrow overhand grip.",
            "Keep your upper arms vertical beside your ears and core braced.",
            "Bend your elbows to lower the bar slowly behind your head.",
            "Extend your elbows smoothly to press the bar back overhead."
        ],
        "Overhead Tricep Extension (Cable)": [
            "Attach a rope to a low pulley, face away from the machine, and hold the rope behind your head with elbows bent.",
            "Step forward into a staggered stance and lean your torso slightly forward.",
            "Extend your elbows to press the rope forward and overhead until your arms are straight.",
            "Lower the rope slowly back behind your head for a full tricep stretch."
        ],
        "Overhead Tricep Extension (Dumbbell)": [
            "Sit or stand holding one dumbbell overhead with both hands under the top plate (or one dumbbell per hand).",
            "Keep your upper arms close to your ears and your ribcage tucked down.",
            "Lower the weight slowly behind your head until your forearms pass parallel.",
            "Squeeze your triceps to extend your arms back to the top."
        ],
        "Pallof Press": [
            "Set a cable pulley to chest height, stand sideways to the machine, and hold the handle at your sternum with both hands.",
            "Step out to create tension, bend your knees slightly, and brace your core and glutes.",
            "Press your hands straight out in front of your chest, resisting the cable's pull to twist your torso.",
            "Hold at full arm extension for a second, then bring your hands back to your chest with control."
        ],
        "Pec Deck (Machine)": [
            "Adjust the pec deck seat so your upper arms are parallel to the floor when gripping the handles or pads.",
            "Keep your back flat against the pad and your chest lifted.",
            "Squeeze your pecs to bring the arms together in front of your chest, pausing briefly at the center.",
            "Return the handles slowly outward to a controlled stretch without letting the stack slam."
        ],
        "Pendlay Row": [
            "Set a barbell on the floor, hinge forward until your torso is nearly parallel to the ground, and grip the bar wider than shoulder-width.",
            "Brace your core and pull the bar explosively off the floor to your lower chest.",
            "Keep your torso angle fixed without using leg drive or jerking upward.",
            "Lower the bar all the way back to a dead stop on the floor between every rep."
        ],
        "Pike Push Up": [
            "Assume a downward-dog pike position with your hands shoulder-width apart and hips piked high in the air.",
            "Look back toward your feet and keep your legs as straight as comfortable.",
            "Bend your elbows to lower the crown of your head forward toward the floor in front of your hands.",
            "Press forcefully through your palms back to the pike position."
        ],
        "Pistol Squat": [
            "Stand on one leg with your opposite leg extended straight out in front of you.",
            "Extend your arms forward for counterbalance and brace your core.",
            "Lower yourself all the way down on your standing leg while keeping your heel flat on the floor.",
            "Drive through your standing foot to press back up to full standing."
        ],
        "Plank": [
            "Place your forearms on the floor with elbows directly under your shoulders and step your feet back into a straight line.",
            "Squeeze your glutes, quads, and abs so your hips neither sag nor pike upward.",
            "Keep your neck neutral by looking at the floor between your hands.",
            "Hold the rigid position while breathing steadily for the entire duration."
        ],
        "Plate Pinch Hold": [
            "Pinch one or two smooth weight plates together between your thumb and fingers at your side.",
            "Stand upright with your arm straight and shoulders level.",
            "Squeeze your fingers and thumb tightly to prevent the plates from slipping.",
            "Hold for the target duration, then lower the plates carefully to the floor."
        ],
        "Plate Press": [
            "Stand or lie on a bench holding a weight plate flat between both palms at chest height.",
            "Press your palms inward hard against the plate to activate your inner chest.",
            "Push the plate straight out in front of your chest until your arms are extended.",
            "Pull the plate back to your chest slowly while maintaining constant inward pressure."
        ],
        "Power Clean": [
            "Set up over a barbell with feet hip-width apart, shoulders slightly ahead of the bar, and back flat.",
            "Push through the floor smoothly to knee height, then explode upward with your hips and shrug.",
            "Pull yourself rapidly under the bar to catch it on your front delts in a quarter-squat.",
            "Stand tall to finish the rep, then lower the bar under control to the floor."
        ],
        "Preacher Curl (Dumbbell)": [
            "Sit at a preacher bench with your upper arm resting flat against the angled pad and hold a dumbbell.",
            "Start with your arm nearly straight and your shoulder locked into the pad.",
            "Curl the dumbbell upward toward your shoulder without lifting your elbow off the pad.",
            "Lower the dumbbell slowly to a controlled stretch at the bottom."
        ],
        "Preacher Curl (EZ Bar)": [
            "Sit at a preacher bench with your armpits snug over the top of the pad and grip an EZ bar on the inner angled grips.",
            "Lower the bar under control until your arms are nearly fully extended.",
            "Curl the bar smoothly upward until your forearms are nearly vertical.",
            "Pause briefly at the top, then lower slowly without bouncing at the bottom."
        ],
        "Preacher Curl (Machine)": [
            "Adjust the seat height on the preacher curl machine so your elbows align with the pivot axis.",
            "Rest your upper arms on the pad and grip the handles with palms up.",
            "Curl the handles upward smoothly and squeeze your biceps at the top.",
            "Lower the handles under control without letting the weight stack slam."
        ],
        "Pull-Up": [
            "Grip a pull-up bar with an overhand grip slightly wider than shoulder-width and hang with arms fully extended.",
            "Pull your shoulder blades down and back, then drive your elbows down to lift your chest toward the bar.",
            "Continue pulling until your chin clears the bar without craning your neck.",
            "Lower yourself under control back to a full dead hang."
        ],
        "Push Press": [
            "Rack a barbell across your front shoulders with feet hip-width apart and core braced.",
            "Perform a quick, shallow dip by bending your knees slightly while keeping your torso upright.",
            "Drive explosively upward through your legs and immediately press the bar overhead to lockout.",
            "Lower the bar under control back to your shoulders before the next rep."
        ],
        "Push Up": [
            "Start in a high plank with your hands slightly wider than shoulder-width and your body forming a straight line.",
            "Brace your core and glutes, then lower your chest toward the floor with elbows angled at roughly 45 degrees.",
            "Descend until your chest is just above the ground.",
            "Press powerfully through your palms to return to full arm extension."
        ],
        "Rack Pull": [
            "Set a barbell on safety pins in a power rack just below or at knee height.",
            "Stand close to the bar, hinge at the hips to grip it outside your shins, and flatten your back.",
            "Drive your hips forward to lift the bar to full lockout, squeezing your glutes and upper back.",
            "Hinge back under control to rest the bar gently on the pins."
        ],
        "Rear Delt Fly (Cable)": [
            "Set two cable pulleys at shoulder height and cross-grip the left handle with your right hand and vice versa.",
            "Step back slightly with arms extended in front of your chest.",
            "Sweep both arms outward and backward in a wide arc by squeezing your rear delts.",
            "Return your hands slowly back in front of your chest without letting the weights touch."
        ],
        "Rear Delt Fly (Dumbbell)": [
            "Hinge forward at the hips until your torso is nearly parallel to the floor, holding dumbbells hanging beneath your chest.",
            "Keep a soft bend in your elbows and raise both arms straight out to your sides.",
            "Squeeze your rear delts and upper back at the top without swinging your torso.",
            "Lower the dumbbells slowly back beneath your chest."
        ],
        "Rear Delt Fly (Machine)": [
            "Face the pec deck/reverse fly machine, adjust the seat so the handles are at shoulder height, and grip them with palms facing down or inward.",
            "Keep your chest pressed against the pad and a slight bend in your elbows.",
            "Pull the handles backward in a wide arc until your arms align with your shoulders.",
            "Return the handles slowly forward under control."
        ],
        "Reverse Crunch": [
            "Lie on your back with your knees bent at 90 degrees, feet off the floor, and palms pressed down at your sides.",
            "Exhale and contract your lower abs to curl your knees toward your chest and lift your hips slightly off the mat.",
            "Pause briefly at the top without swinging your legs for momentum.",
            "Lower your hips and legs slowly back to the starting position while keeping tension on your core."
        ],
        "Reverse Curl (Barbell)": [
            "Stand upright holding a barbell with an overhand (pronated) grip at shoulder-width.",
            "Pin your elbows to your sides and keep your wrists straight.",
            "Curl the bar upward toward your shoulders using your brachioradialis and forearm extensors.",
            "Lower the bar slowly back to full extension without letting your elbows drift forward."
        ],
        "Reverse Curl (Cable)": [
            "Attach a straight bar to a low cable pulley and grip it with an overhand, shoulder-width grip.",
            "Stand tall with your elbows tucked at your sides.",
            "Curl the bar upward toward your chest while keeping your wrists flat and neutral.",
            "Lower the bar under control while maintaining constant cable tension."
        ],
        "Reverse Curl (EZ Bar)": [
            "Grip an EZ curl bar with an overhand grip on the outer angled handles.",
            "Keep your elbows locked at your sides and core braced.",
            "Curl the bar up toward shoulder height without flexing your wrists backward.",
            "Lower the bar slowly back to straight arms."
        ],
        "Reverse Grip Tricep Pushdown": [
            "Attach a straight bar to a high cable pulley and grip it with an underhand (palms-up) grip at shoulder-width.",
            "Pin your elbows tightly to your sides.",
            "Push the bar downward until your arms are fully extended and squeeze your triceps.",
            "Return the bar slowly up to chest height while keeping your elbows stationary."
        ],
        "Reverse Hyperextension": [
            "Lie face down on a reverse hyperextension machine with your hips at the edge of the pad and ankles secured in the strap.",
            "Grip the front handles tightly and let your legs hang downward.",
            "Squeeze your glutes and hamstrings to swing your legs upward until your body is roughly horizontal.",
            "Lower your legs slowly under control without letting your lower back over-arch."
        ],
        "Reverse Lunge (Barbell)": [
            "Support a barbell across your upper back and stand with feet hip-width apart.",
            "Step one foot straight backward into a lunge while keeping your front shin mostly vertical.",
            "Lower until your back knee hovers just above the floor and your front thigh is parallel.",
            "Drive through your front heel to step your back foot forward to the starting stance."
        ],
        "Reverse Lunge (Dumbbell)": [
            "Stand upright holding a dumbbell in each hand at your sides.",
            "Step backward with one leg and bend both knees to 90 degrees.",
            "Keep your chest tall and front knee tracking over your toes.",
            "Push through your front foot to return to standing and alternate legs."
        ],
        "Reverse Wrist Curl (Barbell)": [
            "Sit on a bench and rest your forearms on your thighs or the bench with palms facing down, holding a light barbell.",
            "Let your wrists drop downward into full flexion.",
            "Extend your wrists upward by lifting the backs of your hands toward the ceiling.",
            "Lower the bar slowly back to the starting stretch without lifting your forearms."
        ],
        "Reverse Wrist Curl (Dumbbell)": [
            "Sit on a bench with your forearms resting on your thighs and hold a light dumbbell in each hand with palms facing down.",
            "Allow your wrists to bend downward smoothly under the weight.",
            "Curl the backs of your hands upward as far as comfortable, squeezing your forearm extensors.",
            "Lower the dumbbells slowly back to the stretched bottom position."
        ],
        "Ring Dips": [
            "Support yourself above gymnastic rings with straight arms and turn the rings slightly out if able.",
            "Keep the rings close to your sides and bend your elbows to lower your body until your shoulders reach your hands.",
            "Maintain a tight core without letting your legs swing.",
            "Press forcefully back up to full elbow lockout."
        ],
        "Ring Push Up": [
            "Set gymnastic rings just above the floor, grip them firmly, and assume a high plank position.",
            "Stabilize the rings close to your torso and lower your chest between them.",
            "Keep your core tight to prevent your hips from sagging as you reach the bottom stretch.",
            "Press back up to lockout and turn the rings slightly outward at the top if desired."
        ],
        "Romanian Deadlift (Barbell)": [
            "Hold a barbell at hip level with feet hip-width apart and a slight, fixed bend in your knees.",
            "Push your hips straight back while keeping the bar gliding down your thighs and shins.",
            "Stop when you feel a deep hamstring stretch (usually mid-shin) with a flat back.",
            "Drive your hips forward to return to standing and squeeze your glutes."
        ],
        "Romanian Deadlift (Dumbbell)": [
            "Stand tall holding a dumbbell in each hand in front of your thighs with knees softly bent.",
            "Hinge at the hips by pushing your glutes backward and keeping the weights close to your legs.",
            "Lower until your torso is near parallel or you feel a strong hamstring stretch without rounding your spine.",
            "Push through your heels and drive your hips forward to stand upright."
        ],
        "Rotary Torso (Machine)": [
            "Sit in the rotary torso machine, secure your knees against the pad, and grip the upper handles.",
            "Set the machine so your torso starts rotated to one side.",
            "Engage your obliques to rotate your lower body (or upper torso, depending on the machine) smoothly to the center and across.",
            "Return slowly to the starting angle without letting the weight stack slam."
        ],
        "Rowing Machine": [
            "Sit on the rower, strap your feet securely into the footplates, and grip the handle with an overhand grip.",
            "Start at the catch with knees bent, arms straight, and torso hinged slightly forward.",
            "Drive powerfully back with your legs first, then lean back slightly and pull the handle to your lower ribs.",
            "Reverse the sequence smoothly—extend arms, hinge forward, then bend knees—into the next stroke."
        ],
        "Rucking": [
            "Load a sturdy backpack with your target weight, wearing it high and snug against your upper back.",
            "Stand tall with shoulders back and core lightly braced.",
            "Walk at a brisk, purposeful pace with a natural stride and steady arm swing.",
            "Maintain good posture throughout the distance or time goal without leaning excessively forward."
        ],
        "Run": [
            "Start with a light dynamic warm-up, then adopt an upright posture with a slight forward lean from the ankles.",
            "Keep your elbows bent near 90 degrees and swing your arms smoothly forward and back.",
            "Land lightly beneath your center of mass with quick, rhythmic strides.",
            "Breathe steadily and maintain your target pace over the planned distance or duration."
        ],
        "Russian Twist": [
            "Sit on the floor with your knees bent, heels lightly resting on the mat or lifted for more challenge, and lean back slightly.",
            "Keep your spine tall and clasp your hands (or hold a weight) in front of your chest.",
            "Rotate your torso to tap your hands or weight toward the floor beside your right hip.",
            "Twist smoothly across to the left side while keeping your core braced throughout."
        ],
        "Safety Bar Squat": [
            "Step under a safety squat bar, rest the padded yoke over your shoulders, and grip the front handles.",
            "Unrack the bar and step back with feet shoulder-width apart.",
            "Squat down smoothly to parallel or below while keeping your torso upright.",
            "Drive through mid-foot to stand back up cleanly."
        ],
        "Sandbag Carry": [
            "Squat down, wrap your arms around a heavy sandbag, and hug it tightly against your chest or hoist it onto one shoulder.",
            "Stand tall with your core braced and glutes engaged so you don't lean backward.",
            "Walk forward with short, steady steps while breathing behind a braced midsection.",
            "Set the sandbag down carefully by squatting and hinging with a flat back."
        ],
        "Scaption Raise": [
            "Stand tall holding dumbbells at your sides with thumbs pointing upward.",
            "Raise both arms forward at a 30–45 degree angle (in the scapular plane) rather than straight ahead or directly sideways.",
            "Stop when your hands reach shoulder height without shrugging.",
            "Lower the dumbbells slowly back to your sides."
        ],
        "Scissor Kicks": [
            "Lie flat on your back with your lower back pressed into the floor and your hands under your hips or at your sides.",
            "Lift both straight legs a few inches off the ground.",
            "Cross one leg over the other horizontally in a smooth alternating scissor motion.",
            "Keep your core tight and movements controlled for the entire timed set."
        ],
        "Seal Row": [
            "Lie face down on an elevated flat bench with a loaded barbell resting directly underneath you.",
            "Reach down to grip the bar slightly wider than shoulder-width.",
            "Pull the bar straight up until it touches the underside of the bench, squeezing your mid-back.",
            "Lower the barbell slowly back to full arm extension without letting your chest lift."
        ],
        "Seated Arnold Press": [
            "Sit upright on a bench with back support holding dumbbells at shoulder height with palms facing your chest.",
            "Press the weights overhead while rotating your palms forward until your arms lock out.",
            "Keep your lower back pressed gently against the pad without arching.",
            "Reverse the rotation slowly as you lower the dumbbells back in front of your shoulders."
        ],
        "Seated Cable Row": [
            "Sit on the cable row bench with feet braced on the platform, knees slightly bent, and grip the V-handle.",
            "Sit tall with your chest up and pull the handle smoothly into your lower abdomen.",
            "Squeeze your shoulder blades together at the end of the pull without leaning far back.",
            "Extend your arms forward slowly to feel a controlled stretch in your lats."
        ],
        "Seated Leg Curl (Machine)": [
            "Sit in the seated leg curl machine with the back pad adjusted and the lap pad locked snugly over your thighs.",
            "Place your lower legs over the roller pad just above your heels.",
            "Pull your heels down and back underneath the seat by squeezing your hamstrings.",
            "Control the roller slowly back up until your legs are nearly straight."
        ],
        "Shoulder Press (Dumbbell)": [
            "Sit on an upright bench (or stand) holding dumbbells at shoulder height with palms facing forward.",
            "Brace your core and press both dumbbells straight overhead until your arms are extended.",
            "Avoid clanking the weights together or flaring your ribs at the top.",
            "Lower the dumbbells slowly back to ear level."
        ],
        "Shoulder Press (Machine)": [
            "Adjust the seat height so the handles start just above shoulder level and sit firmly against the backrest.",
            "Grip the handles and press smoothly upward until your arms are nearly locked out.",
            "Keep your head and upper back neutral against the pad.",
            "Lower the handles slowly back to the starting position without letting the stack rest."
        ],
        "Shoulder Press (Smith Machine)": [
            "Place an upright bench inside a Smith machine so the bar clears your face as it descends.",
            "Grip the bar slightly wider than shoulder-width, unrack it, and lower it slowly to chin or collarbone height.",
            "Brace your core and press the bar smoothly back up to lockout.",
            "Keep your wrists stacked directly under the bar throughout every rep."
        ],
        "Shrug (Barbell)": [
            "Stand upright holding a barbell in front of your thighs with an overhand grip at shoulder-width.",
            "Keep your arms straight and core braced.",
            "Elevate your shoulders straight up toward your ears and hold the peak squeeze for a second.",
            "Lower the bar slowly back to the starting position without rolling your shoulders."
        ],
        "Shrug (Cable)": [
            "Attach a straight bar to a low cable pulley and stand upright holding it in front of your thighs.",
            "Keep your arms straight and torso motionless.",
            "Shrug your shoulders straight upward toward your ears, squeezing your upper traps.",
            "Lower the bar smoothly under control while keeping constant cable tension."
        ],
        "Shrug (Dumbbell)": [
            "Stand tall holding a pair of heavy dumbbells at your sides with palms facing inward.",
            "Keep your arms straight and elevate your shoulders straight up toward your ears.",
            "Pause for a second at the top to maximize upper-trap contraction.",
            "Lower the dumbbells slowly to a full stretch at the bottom."
        ],
        "Shrug (Smith Machine)": [
            "Set the Smith machine bar at thigh height, stand upright, and grip it shoulder-width apart.",
            "Unrack the bar and let your arms hang straight down.",
            "Shrug your shoulders straight upward toward your ears and pause briefly at the top.",
            "Lower the bar smoothly back to full shoulder depression."
        ],
        "Side Lunge (Dumbbell)": [
            "Stand tall holding dumbbells at your sides or in front of your chest with feet together.",
            "Take a wide step straight out to the right, keeping your left leg straight and both feet pointing forward.",
            "Sit your hips back over your right heel until your right thigh is roughly parallel to the floor.",
            "Push forcefully off your right foot to return to the standing starting position."
        ],
        "Side Lying Lateral Raise": [
            "Lie on your side on a flat bench or mat with your bottom arm supporting your head and a light dumbbell in your top hand.",
            "Rest the dumbbell lightly in front of your top hip with a slight elbow bend.",
            "Raise the dumbbell upward in a vertical arc until your arm points straight toward the ceiling.",
            "Lower the weight slowly back to the starting position."
        ],
        "Side Plank": [
            "Lie on your side with your elbow directly under your shoulder and your feet stacked or staggered.",
            "Brace your obliques and lift your hips off the floor until your body forms a straight line from head to heels.",
            "Keep your chest open and avoid letting your hips drop toward the mat.",
            "Hold the position steadily for the target duration before switching sides."
        ],
        "Single Arm Cable Chest Press": [
            "Set a cable pulley to chest height, face away in a staggered stance, and hold the handle at your chest with one hand.",
            "Brace your core to keep your torso from twisting.",
            "Press the handle straight forward until your arm is fully extended.",
            "Return the handle slowly back to your chest while resisting rotation."
        ],
        "Single Arm Cable Pushdown": [
            "Attach a D-handle to a high cable pulley and grip it with one hand (overhand or underhand).",
            "Pin your working elbow to your side and stand tall.",
            "Extend your elbow smoothly downward until your arm is completely straight.",
            "Control the handle back up to 90 degrees before the next rep."
        ],
        "Single Arm Cable Row": [
            "Attach a D-handle to a mid-height cable pulley, step back into a staggered stance, and grip it with one hand.",
            "Brace your core and pull the handle back toward your hip while keeping your torso square.",
            "Squeeze your lat at the end of the pull without twisting your body.",
            "Extend your arm slowly forward to allow a full stretch in your shoulder blade."
        ],
        "Single Arm Dumbbell Bench Press": [
            "Lie on a flat bench holding one dumbbell at your chest and place your free hand on your hip or out for balance.",
            "Brace your abs hard to keep your torso square on the bench.",
            "Press the dumbbell straight up over your shoulder to full extension.",
            "Lower the weight slowly back to your chest without letting your body twist."
        ],
        "Single Arm Lat Pulldown": [
            "Attach a D-handle to a high cable pulley and sit or kneel facing the machine.",
            "Grip the handle with one hand, palm facing forward or inward, and brace your core.",
            "Pull your elbow down toward your hip until your hand reaches shoulder height.",
            "Control the handle back overhead to a full lat stretch."
        ],
        "Single Arm Overhead Tricep Extension": [
            "Sit or stand holding one dumbbell overhead in one hand with your palm facing forward or inward.",
            "Keep your upper arm vertical beside your ear (use your free hand to steady your elbow if needed).",
            "Lower the dumbbell slowly behind your opposite shoulder.",
            "Extend your elbow to press the weight straight back overhead."
        ],
        "Single Leg Calf Raise (Dumbbell)": [
            "Stand on a step or weight plate on one foot, holding a dumbbell in the same-side hand and bracing with your free hand.",
            "Lower your heel slowly below the edge of the step for a deep calf stretch.",
            "Push through the ball of your foot to rise as high onto your toes as possible.",
            "Pause briefly at the top and repeat for all reps before switching legs."
        ],
        "Single Leg Extension": [
            "Sit in the leg extension machine with one ankle behind the roller pad and your back firmly against the seat.",
            "Grip the side handles to stabilize your hips.",
            "Extend your working leg smoothly until straight and hold the quad contraction for a second.",
            "Lower the pad slowly under control and finish all reps before switching legs."
        ],
        "Single Leg Hip Thrust": [
            "Rest your upper back against a bench, plant one foot flat on the floor, and lift the opposite leg bent at 90 degrees.",
            "Brace your core and keep your pelvis level.",
            "Drive through your planted heel to thrust your hips up until your torso is parallel to the floor.",
            "Squeeze your glute at the top, then lower under control and complete all reps before switching legs."
        ],
        "Single Leg Romanian Deadlift (Dumbbell)": [
            "Stand on one leg holding a dumbbell in the opposite hand (or one in each hand) with a soft knee bend.",
            "Hinge forward at the hips while extending your free leg straight back behind you for balance.",
            "Lower the weight along your standing shin until your torso is roughly parallel to the floor.",
            "Drive through your standing heel and hamstrings to return to an upright stance."
        ],
        "Single Leg Romanian Deadlift (Kettlebell)": [
            "Hold a kettlebell in one hand and balance on the opposite leg with a slight bend in your standing knee.",
            "Keep your hips square to the floor as you hinge forward and kick your free leg straight back.",
            "Lower the kettlebell toward mid-shin while maintaining a flat back.",
            "Contract your hamstring and glute to pull your torso back upright."
        ],
        "Sissy Squat": [
            "Stand holding a rack or post lightly for balance with feet hip-width apart.",
            "Rise onto the balls of your feet, push your knees forward, and lean your torso backward in one straight line.",
            "Lower down as far as comfortable while feeling a deep stretch in your quads.",
            "Drive through the balls of your feet and contract your quads to pull yourself back upright."
        ],
        "Sit-Up": [
            "Lie on your back with your knees bent, feet flat on the floor (or anchored), and hands across your chest or behind your ears.",
            "Exhale and engage your abs to lift your entire torso up toward your thighs.",
            "Avoid jerking your neck or swinging your arms to generate momentum.",
            "Lower your torso back down vertebra by vertebra with control."
        ],
        "SkiErg": [
            "Stand facing the SkiErg about an arm's length back and grip both handles overhead.",
            "Initiate the pull by driving your hands downward while engaging your abs and hinging slightly at the hips.",
            "Follow through until your hands pass your hips with arms extending backward.",
            "Reach back up smoothly to full extension as you rise onto your toes or tall stance for the next stroke."
        ],
        "Skull Crusher (Barbell)": [
            "Lie on a flat bench holding a barbell or EZ bar straight above your chest with a narrow grip.",
            "Angle your upper arms slightly back and keep them locked in place.",
            "Bend your elbows to lower the bar smoothly toward your forehead or just behind your head.",
            "Extend your elbows forcefully to return the bar to the starting position."
        ],
        "Skull Crusher (Dumbbell)": [
            "Lie flat on a bench holding a pair of dumbbells above your shoulders with palms facing each other.",
            "Keep your upper arms fixed vertically (or angled slightly back).",
            "Bend your elbows to lower the dumbbells down beside your temples.",
            "Press the weights back up to full extension by squeezing your triceps."
        ],
        "Sled Pull": [
            "Attach a harness or straps to a weighted sled and face the sled (or face away for forward drags).",
            "Drop into an athletic half-squat with your core braced and back flat.",
            "Take short, powerful steps backward (or forward) to keep the sled moving smoothly.",
            "Maintain constant tension on the straps for the entire distance."
        ],
        "Sled Push": [
            "Place your hands firmly on the vertical poles of the weighted sled and lean your torso forward at roughly 45 degrees.",
            "Brace your core, keep your arms locked or slightly bent, and align your spine in a straight line.",
            "Drive forcefully through the balls of your feet with powerful, steady strides.",
            "Keep your head neutral and push smoothly through the entire distance."
        ],
        "Slider Leg Curl": [
            "Lie on your back with your knees bent and heels resting on furniture sliders or towels on a smooth floor.",
            "Bridge your hips up off the floor into a straight line from shoulders to knees.",
            "Slowly slide your heels forward until your legs are nearly straight while keeping your hips lifted.",
            "Pull your heels back toward your glutes by squeezing your hamstrings strongly."
        ],
        "Smith Machine Close Grip Bench": [
            "Lie on a flat bench inside a Smith machine and grip the bar at shoulder-width.",
            "Unrack the bar and lower it slowly to your lower chest with your elbows tucked close to your sides.",
            "Pause briefly at the bottom without bouncing off your chest.",
            "Press the bar back up smoothly to lock out your triceps."
        ],
        "Smith Machine Split Squat": [
            "Set the Smith machine bar across your upper back, place one foot forward and the other staggered behind you.",
            "Unrack the bar and brace your core.",
            "Lower straight down until your front thigh is parallel to the floor and your back knee nears the ground.",
            "Push through your front foot to drive back up to the starting position."
        ],
        "Smith Machine Squat": [
            "Position the Smith machine bar across your upper traps with your feet slightly ahead of the bar.",
            "Unrack by rotating the bar and brace your core.",
            "Lower into a squat until your thighs are parallel to the floor while keeping your back flat.",
            "Press through your feet to return to standing."
        ],
        "Snatch (Barbell)": [
            "Set up over a barbell with a wide snatch grip, hips low, chest up, and back flat.",
            "Pull smoothly off the floor past your knees, then extend your hips explosively.",
            "Drop quickly underneath the bar to catch it overhead in an overhead squat with locked arms.",
            "Stand up smoothly to full extension with the bar stabilized overhead."
        ],
        "Snatch Grip Deadlift": [
            "Stand with feet hip-width apart and grip the barbell with a very wide snatch grip near the collar rings.",
            "Drop your hips slightly lower than a conventional deadlift, flatten your back, and brace your core.",
            "Drive through your legs and keep the bar close to your body as you stand to full lockout.",
            "Lower the bar under control by hinging at the hips and bending your knees."
        ],
        "Spider Curl (Barbell)": [
            "Lie chest-down on an incline bench set to about 45 degrees and let your arms hang straight down holding a barbell.",
            "Keep your upper arms perpendicular to the floor and curl the bar up toward your shoulders.",
            "Squeeze your biceps hard at the top contraction.",
            "Lower the bar slowly back to straight arms without swinging."
        ],
        "Spider Curl (Dumbbell)": [
            "Lie chest-down on an incline bench with a dumbbell in each hand hanging straight toward the floor.",
            "Keep your elbows fixed in place and curl both dumbbells upward.",
            "Pause briefly at the top to maximize peak bicep contraction.",
            "Lower the dumbbells under control to full extension."
        ],
        "Stair Climber": [
            "Step onto the stair climber, stand upright, and lightly rest your hands on the side rails for balance only.",
            "Step smoothly onto each moving tread with your whole foot rather than just your toes.",
            "Drive through your glutes and quads to climb without leaning your body weight onto the rails.",
            "Maintain a steady, rhythmic pace for the target duration."
        ],
        "Standing Cable Oblique Crunch": [
            "Attach a single handle to a high pulley, stand sideways to the cable, and hold the handle beside your shoulder.",
            "Brace your core and keep your hips still as you crunch your ribcage sideways toward your hip.",
            "Squeeze your obliques hard at the bottom of the side bend.",
            "Return smoothly to the upright starting position while maintaining tension."
        ],
        "Standing Leg Curl (Machine)": [
            "Stand at the single-leg curl machine with your working thigh braced against the front pad and the roller behind your ankle.",
            "Hold the support handles and keep your hips pressed against the pad.",
            "Curl your heel up toward your glute in a smooth, controlled arc.",
            "Lower your leg slowly back to the starting position before switching sides."
        ],
        "Step-Up (Barbell)": [
            "Place a barbell across your upper back and stand facing a sturdy knee-high box or bench.",
            "Plant your entire right foot firmly on top of the box.",
            "Drive through your right heel and quad to stand all the way up onto the box without pushing off your back toes.",
            "Step down slowly with control and complete all reps or alternate sides."
        ],
        "Step-Up (Dumbbell)": [
            "Hold a dumbbell in each hand at your sides and face a sturdy bench or plyo box.",
            "Place one foot flat on top of the box and lean slightly forward over that leg.",
            "Press through your elevated foot to stand tall on the box.",
            "Lower yourself slowly back down to the floor with control."
        ],
        "Stiff Leg Deadlift (Barbell)": [
            "Stand with feet hip-width apart and hold a barbell with an overhand grip just outside your thighs.",
            "Keep your legs nearly straight with only a minimal knee unlock.",
            "Hinge at the hips and lower the bar straight down toward your feet while keeping your back flat.",
            "Pull back up to standing by squeezing your hamstrings and glutes."
        ],
        "Stiff Leg Deadlift (Dumbbell)": [
            "Hold a pair of dumbbells in front of your thighs with feet hip-width apart and legs nearly straight.",
            "Push your hips back and lower the dumbbells down toward the tops of your feet with a neutral spine.",
            "Stop when you feel a deep hamstring stretch without rounding your lower back.",
            "Drive your hips forward to stand back up tall."
        ],
        "Straight Arm Lat Pulldown": [
            "Attach a straight bar or rope to a high pulley, step back, and hinge slightly at the hips with arms straight overhead.",
            "Keep a soft lock in your elbows and sweep the bar down in an arc toward your thighs.",
            "Squeeze your lats hard when the bar touches your upper legs.",
            "Raise the bar slowly back overhead while resisting the weight."
        ],
        "Sumo Deadlift (Barbell)": [
            "Take a wide stance with toes pointed outward and grip the barbell inside your knees with straight arms.",
            "Open your knees out, lift your chest, and wedge your hips close to the bar.",
            "Push the floor apart with your feet and drive your hips forward to stand upright.",
            "Lower the bar under control back to the floor by pushing your hips back."
        ],
        "Svend Press": [
            "Stand tall holding one or two light weight plates sandwiched between your palms at chest height.",
            "Squeeze the plates together tightly to engage your pectorals.",
            "Press the plates straight out in front of you until your arms are extended.",
            "Draw them back to your chest slowly while keeping continuous inward squeeze."
        ],
        "Swimming": [
            "Enter the water, streamline your body horizontally, and keep your head aligned with your spine.",
            "Reach forward smoothly with each stroke, catch the water with a high elbow, and pull past your hip.",
            "Coordinate a steady flutter or whip kick from your hips while rotating your torso naturally.",
            "Exhale steadily underwater and turn your head smoothly to inhale in rhythm with your stroke."
        ],
        "Swiss Ball Crunch": [
            "Sit on a stability ball and walk your feet forward until the ball supports your lower and mid-back.",
            "Place your fingertips behind your ears, let your torso extend slightly over the ball, and brace your abs.",
            "Exhale and curl your ribcage upward toward your hips without letting the ball roll.",
            "Lower back over the ball slowly to feel a gentle stretch in your abs before the next rep."
        ],
        "Swiss Ball Leg Curl": [
            "Lie on your back with your calves and heels resting on top of a stability ball and arms out for balance.",
            "Bridge your hips up into a straight line from shoulders to ankles.",
            "Bend your knees to roll the ball smoothly in toward your glutes while keeping your hips elevated.",
            "Extend your legs slowly to roll the ball back out under control."
        ],
        "T-Bar Row": [
            "Straddle a T-bar row machine or landmine barbell, hinge forward at the hips with a flat back, and grip the handles.",
            "Brace your core and pull the weight toward your lower chest.",
            "Squeeze your mid-back and lats at the top while keeping your torso angle steady.",
            "Lower the weight slowly to full arm extension without letting your shoulders round."
        ],
        "Tate Press": [
            "Lie on a flat bench holding a pair of dumbbells above your chest with palms facing your feet.",
            "Flare your elbows outward and bend them to lower the ends of the dumbbells inward toward your chest.",
            "Lightly touch the dumbbell heads to your chest while keeping your upper arms stationary.",
            "Extend your elbows to press the dumbbells back up to the starting position."
        ],
        "Thruster (Barbell)": [
            "Rack a barbell across your front delts with elbows up and feet shoulder-width apart.",
            "Descend into a full front squat until your thighs are at least parallel to the floor.",
            "Drive explosively out of the bottom of the squat and use that momentum to press the bar overhead.",
            "Lock out your arms overhead, then lower the bar back to your shoulders as you descend into the next squat."
        ],
        "Thruster (Dumbbell)": [
            "Hold a pair of dumbbells at shoulder height with palms facing inward and feet shoulder-width apart.",
            "Sit your hips back and down into a deep squat while keeping your chest upright.",
            "Push powerfully through your heels and press both dumbbells straight overhead in one fluid motion.",
            "Lower the dumbbells back to your shoulders as you transition smoothly into the next squat."
        ],
        "Tibialis Raise": [
            "Stand with your back leaning against a wall and your feet walked forward about 12–18 inches.",
            "Keep your legs straight and your heels planted on the floor.",
            "Pull your toes and the fronts of your feet upward toward your shins as high as possible.",
            "Hold the contraction at the top for a second, then lower your feet slowly toward the floor."
        ],
        "Tire Flip": [
            "Stand facing a heavy tire with feet wide, squat down, and wedge your hands under the bottom edge.",
            "Keep your back flat, drive your chest into the tire, and extend your hips and legs explosively.",
            "As the tire rises past knee height, quickly switch your hands from pulling to pushing.",
            "Drive the tire forward over its balance point until it slams flat onto the ground."
        ],
        "Toe Touches": [
            "Lie flat on your back and raise your legs straight up toward the ceiling perpendicular to the floor.",
            "Extend your arms straight toward your toes and brace your core.",
            "Exhale and crunch your shoulder blades off the mat, reaching your fingertips toward your feet.",
            "Lower your upper back smoothly to the floor without dropping your legs."
        ],
        "Towel Pull-Up": [
            "Drape one or two sturdy towels over a pull-up bar and grip the ends firmly with neutral palms.",
            "Hang with arms extended and engage your grip, lats, and core.",
            "Pull your chest upward toward your hands by driving your elbows down.",
            "Lower yourself slowly back to a full dead hang while maintaining your grip."
        ],
        "Trap Bar Carry": [
            "Stand inside a loaded trap bar, squat down with a neutral spine, and grip the handles firmly.",
            "Stand up tall, retract your shoulder blades, and brace your core.",
            "Walk forward with short, controlled strides while keeping your torso upright and steady.",
            "Set the bar down safely with a hip hinge when you reach your target distance or time."
        ],
        "Treadmill Running": [
            "Set your desired speed and incline on the treadmill while standing on the side rails, then step onto the belt.",
            "Run tall with your gaze forward, shoulders relaxed, and arms swinging naturally at 90 degrees.",
            "Land lightly beneath your hips near the center of the belt.",
            "Cool down with a gradual speed reduction before stepping off."
        ],
        "Tricep Dip (Parallel Bars)": [
            "Support yourself on parallel bars with straight arms and keep your torso as upright as possible.",
            "Tuck your elbows straight back as you lower your body until your upper arms are parallel to the floor.",
            "Avoid letting your shoulders roll forward at the bottom.",
            "Press powerfully through your palms to lock out your triceps at the top."
        ],
        "Tricep Extension (Machine)": [
            "Sit in the tricep extension machine, rest your upper arms on the pad, and grip the handles.",
            "Keep your back flat against the seat and your elbows anchored.",
            "Press the handles forward/downward until your arms are fully extended.",
            "Return slowly to the bent-arm starting position without letting the weight stack slam."
        ],
        "Tricep Kickback (Cable)": [
            "Set a cable pulley to waist or low height, hinge forward at the hips, and hold the cable end or handle with your elbow bent at 90 degrees.",
            "Pin your upper arm parallel to your torso.",
            "Extend your forearm straight back until your arm is fully straight and squeeze your tricep.",
            "Lower your forearm slowly back to 90 degrees while keeping your upper arm still."
        ],
        "Tricep Kickback (Dumbbell)": [
            "Hinge forward at the hips with a flat back (or brace one hand on a bench) holding a dumbbell with your upper arm parallel to the floor.",
            "Keep your elbow pinned high against your side.",
            "Extend your elbow straight back until your arm is completely straight and hold the squeeze briefly.",
            "Lower the dumbbell slowly back to a 90-degree elbow bend."
        ],
        "Tricep Pressdown (Band)": [
            "Anchor a resistance band overhead on a pull-up bar and grip both sides with your elbows pinned to your ribs.",
            "Stand tall with your core braced and elbows bent at 90 degrees.",
            "Press your hands straight down toward your thighs until your arms lock out.",
            "Control the band slowly back up to the starting position."
        ],
        "Tricep Pushdown (Cable)": [
            "Attach a rope or bar to a high cable pulley, stand tall, and pin your elbows tightly to your sides.",
            "Start with your forearms roughly parallel to the floor.",
            "Push the attachment smoothly downward until your elbows are fully extended.",
            "Pause briefly to squeeze your triceps, then return slowly to 90 degrees."
        ],
        "Tricep Pushdown - Straight Bar": [
            "Attach a straight bar to a high cable pulley and grip it overhand at shoulder-width.",
            "Tuck your elbows to your ribs and lean forward very slightly.",
            "Press the bar straight down toward your thighs until your arms are fully extended.",
            "Control the bar back up to chest height without letting your elbows flare."
        ],
        "Tricep Pushdown - V Bar": [
            "Attach a V-bar to a high cable pulley and grip the angled handles with your elbows pinned to your sides.",
            "Brace your core and keep your upper arms motionless.",
            "Push the V-bar downward until your triceps reach full lockout.",
            "Raise the bar slowly back to 90 degrees while maintaining tension."
        ],
        "Turkish Get-Up": [
            "Lie on your back holding a kettlebell pressed straight up with your right arm, right knee bent, and left limbs angled out.",
            "Roll onto your left forearm, then press onto your left palm while keeping your eyes on the kettlebell overhead.",
            "Bridge your hips up, sweep your left leg back into a half-kneeling lunge, and stand up tall.",
            "Reverse each step carefully back to the floor while keeping the weight locked out overhead."
        ],
        "Underhand Barbell Row": [
            "Hold a barbell with an underhand (supinated) grip at shoulder-width and hinge forward at roughly 45 degrees.",
            "Keep your elbows tucked close to your sides and pull the bar into your lower abdomen.",
            "Squeeze your lower lats and mid-back at the top of the row.",
            "Lower the bar smoothly back to straight arms while maintaining your torso angle."
        ],
        "Underhand Lat Pulldown": [
            "Sit at the lat pulldown station and grip the bar with an underhand, shoulder-width grip.",
            "Lean back slightly and pull the bar down toward your upper chest while keeping your elbows tucked.",
            "Pause briefly at the bottom with your lats engaged.",
            "Extend your arms slowly back overhead to a full stretch."
        ],
        "Upright Row (Barbell)": [
            "Stand upright holding a barbell in front of your thighs with an overhand grip at or slightly wider than shoulder-width.",
            "Lead with your elbows and pull the bar straight up close to your torso until it reaches chest height.",
            "Keep your elbows higher than your wrists at the top without shrugging excessively.",
            "Lower the bar slowly back to straight arms."
        ],
        "Upright Row (Cable)": [
            "Attach a straight bar to a low cable pulley and hold it with an overhand grip in front of your thighs.",
            "Pull the bar straight upward along your body by driving your elbows out and up.",
            "Stop at upper-chest height and pause briefly with your side delts engaged.",
            "Lower the bar smoothly under constant cable tension."
        ],
        "Upright Row (Dumbbell)": [
            "Stand holding a pair of dumbbells in front of your thighs with palms facing your legs.",
            "Drive your elbows up and outward to pull the dumbbells up to chest level.",
            "Keep the weights close to your torso and wrists neutral.",
            "Lower the dumbbells slowly back to your thighs."
        ],
        "V-Up": [
            "Lie flat on your back with your arms extended overhead and legs straight together.",
            "Simultaneously lift your torso and straight legs off the floor, forming a V-shape at your hips.",
            "Reach your hands toward your shins or toes at the peak of the movement.",
            "Lower both your upper body and legs back to the floor with control."
        ],
        "Vacuum": [
            "Stand tall, kneel, or get on all fours with your spine neutral.",
            "Exhale all the air out of your lungs completely.",
            "Draw your belly button inward and upward toward your spine as deeply as possible without inhaling.",
            "Hold the deep contraction for the target duration while taking small, controlled breaths if needed."
        ],
        "Viking Press": [
            "Stand under a Viking press attachment with your feet shoulder-width apart and grip the parallel handles at shoulder height.",
            "Brace your core and keep your torso upright with a slight natural lean.",
            "Press the handles powerfully upward until your arms reach full extension.",
            "Lower the handles slowly back to your shoulders without dropping your chest."
        ],
        "W-Raise": [
            "Hinge forward slightly at the hips (or lie chest-down on an incline bench) holding light dumbbells with palms facing each other.",
            "Pull your elbows up and out while externally rotating your shoulders so your arms form a 'W' shape at the top.",
            "Squeeze your rear delts, mid-traps, and rotator cuff for a brief pause.",
            "Lower the weights slowly back beneath your chest."
        ],
        "Waiter Curl": [
            "Stand holding a single dumbbell with both palms flat underneath the top plate, like a tray.",
            "Keep your elbows tucked at your sides and curl the dumbbell upward in front of your chest.",
            "Press your palms gently upward at the top to keep your wrists neutral and biceps engaged.",
            "Lower the dumbbell slowly back to straight arms."
        ],
        "Walking Lunge (Barbell)": [
            "Rest a barbell across your upper back and stand with space to walk forward.",
            "Step forward into a lunge, lowering your back knee just shy of the floor.",
            "Drive through your front heel and bring your back leg straight through into the next forward lunge.",
            "Continue alternating legs smoothly for the target steps or reps."
        ],
        "Walking Lunge (Dumbbell)": [
            "Hold a dumbbell in each hand at your sides and stand tall.",
            "Step forward with your right leg and lower until both knees form 90-degree angles.",
            "Push through your right foot to step straight into a left-leg lunge.",
            "Maintain an upright torso and steady pace across the floor."
        ],
        "Wall Sit": [
            "Stand with your back flat against a sturdy wall and walk your feet forward about two feet.",
            "Slide down the wall until your thighs are parallel to the floor and your knees are at 90 degrees over your ankles.",
            "Press your lower back gently into the wall and keep your hands off your thighs.",
            "Hold the isometric position steadily for the target duration."
        ],
        "Wide Grip Cable Row": [
            "Attach a wide lat bar to a seated cable row station and sit tall with feet braced.",
            "Grip the bar wider than shoulder-width with an overhand grip.",
            "Pull the bar toward your sternum while flaring your elbows out to target your upper back and rear delts.",
            "Extend your arms forward under control until your shoulder blades protract."
        ],
        "Wide Grip Push Up": [
            "Assume a high plank with your hands placed noticeably wider than shoulder-width.",
            "Brace your core and glutes to maintain a rigid straight body line.",
            "Lower your chest toward the floor while letting your elbows flare slightly outward.",
            "Push forcefully back up to straight arms."
        ],
        "Windmill (Kettlebell)": [
            "Press a kettlebell overhead with one arm, turn both feet slightly away from the loaded side, and keep your eyes on the bell.",
            "Shift your weight onto the loaded-side hip and hinge sideways while sliding your free hand down your front leg.",
            "Keep your overhead arm vertical and locked out throughout the descent.",
            "Drive through your hip and obliques to return to a tall standing position."
        ],
        "Wrist Curl (Barbell)": [
            "Sit on a bench with your forearms resting on your thighs and hold a barbell with palms facing up.",
            "Let the bar roll slightly toward your fingertips as your wrists extend downward.",
            "Curl your fingers and wrists upward toward your forearms, squeezing your forearm flexors.",
            "Lower the bar slowly back to the stretched position."
        ],
        "Wrist Curl (Dumbbell)": [
            "Sit on a bench with your forearm resting along your thigh and hold a dumbbell with your palm facing upward.",
            "Allow your wrist to drop into full extension at the bottom.",
            "Curl your wrist upward to lift the dumbbell as high as possible without lifting your forearm.",
            "Lower the dumbbell slowly back down under control."
        ],
        "Wrist Roller": [
            "Hold the wrist roller straight out in front of you at shoulder height with palms facing down.",
            "Rotate your wrists alternately to wind the cord around the bar and lift the hanging weight.",
            "Continue rolling smoothly until the weight reaches the top of the handle.",
            "Reverse the wrist motion slowly to unroll the weight all the way back down under control."
        ],
        "Zercher Squat": [
            "Hold a barbell in the crooks of your elbows tightly against your torso with hands clasped together.",
            "Stand with feet shoulder-width apart and brace your core hard.",
            "Squat down smoothly between your knees until your elbows nearly touch your thighs.",
            "Drive through your feet to stand tall while keeping your upper back upright."
        ],
        "Zottman Curl": [
            "Stand holding a pair of dumbbells at your sides with palms facing forward.",
            "Curl the weights up to your shoulders with palms up, squeezing your biceps at the top.",
            "Rotate your wrists so your palms face downward (overhand) at the top.",
            "Lower the dumbbells slowly in the overhand position to target your forearms, then rotate back to palms-up at the bottom."
        ],
    ]
}

// MARK: - FreeExerciseDB Integration

struct RawExerciseDBItem: Codable {
    let id: String
    let name: String
    let force: String?
    let level: String?
    let mechanic: String?
    let equipment: String?
    let primaryMuscles: [String]
    let secondaryMuscles: [String]
    let instructions: [String]
    let category: String?
    let images: [String]?
}

enum FreeExerciseDBMapper {
    static func mapPrimaryMuscle(_ str: String) -> String {
        switch str.lowercased() {
        case "abdominals": return "Abs"
        case "chest": return "Chest"
        case "quadriceps": return "Quads"
        case "hamstrings": return "Hamstrings"
        case "glutes": return "Glutes"
        case "calves": return "Calves"
        case "biceps": return "Biceps"
        case "triceps": return "Triceps"
        case "forearms": return "Forearms"
        case "shoulders", "neck": return "Shoulders"
        case "traps", "lats", "middle back", "lower back": return "Back"
        default: return str.capitalized
        }
    }

    static func mapEquipment(_ str: String?) -> (equipment: String, category: String) {
        guard let s = str?.lowercased() else { return ("None", "Other") }
        switch s {
        case "body only": return ("Bodyweight", "Bodyweight")
        case "barbell": return ("Barbell", "Barbell")
        case "dumbbell": return ("Dumbbell", "Dumbbell")
        case "cable": return ("Cable", "Cable")
        case "machine": return ("Machine", "Machine")
        case "kettlebells": return ("Kettlebell", "Kettlebell")
        case "bands": return ("Band", "Other")
        case "e-z curl bar": return ("Barbell", "Barbell")
        case "exercise ball", "foam roll", "medicine ball": return ("Other", "Other")
        default: return (s.capitalized, s.capitalized)
        }
    }

    static func mapKind(category: String?, equipment: String?) -> ExerciseKind {
        let cat = category?.lowercased() ?? ""
        let eq = equipment?.lowercased() ?? ""
        if cat == "cardio" { return .distanceDuration }
        if eq == "body only" { return .bodyweight }
        return .weightReps
    }

    static func toExercise(_ item: RawExerciseDBItem) -> Exercise {
        let (eq, cat) = mapEquipment(item.equipment)
        let primary = item.primaryMuscles.first.map(mapPrimaryMuscle) ?? "Other"
        let secondaries = item.secondaryMuscles.map(mapPrimaryMuscle)
        let kind = mapKind(category: item.category, equipment: item.equipment)
        let imageURL = item.images?.first.map {
            "https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/\($0)"
        }
        
        return Exercise(
            id: item.id,
            name: item.name,
            aliases: [],
            muscleGroup: primary,
            secondaryMuscles: secondaries,
            equipment: eq,
            category: cat,
            kind: kind,
            instructions: item.instructions,
            imageAsset: imageURL
        )
    }
}

enum FreeExerciseDBService {
    static var cacheURL: URL {
        let paths = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let dir = paths[0].appendingPathComponent("StrongMe", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("free_exercises_cache.json")
    }

    static func loadCachedExercises() -> [Exercise]? {
        guard let data = try? Data(contentsOf: cacheURL),
              let list = try? JSONDecoder().decode([Exercise].self, from: data),
              !list.isEmpty else {
            return nil
        }
        return list
    }

    static func fetchAndCacheOnlineDB() async -> [Exercise]? {
        guard let url = URL(string: "https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json") else {
            return nil
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let rawItems = try JSONDecoder().decode([RawExerciseDBItem].self, from: data)
            let exercises = rawItems.map(FreeExerciseDBMapper.toExercise)
            if let encoded = try? JSONEncoder().encode(exercises) {
                try? encoded.write(to: cacheURL, options: .atomic)
            }
            return exercises
        } catch {
            return nil
        }
    }
}
