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
                        instructions: [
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
