import 'tutorial_model.dart';

List<Tutorial> tutorialsData = [
  // ---------------- PASSING ----------------
  Tutorial(
    id: "1",
    title: "Basic Passing Technique",
    category: "Passing",
    image: "",
    video: "https://www.youtube.com/results?search_query=Basic+Passing+Technique+Football",
    steps: [
      "Stand with feet shoulder-width apart.",
      "Plant your non-kicking foot beside the ball.",
      "Strike the ball with the inside of your foot.",
      "Follow through toward your target.",
    ],
    quiz: [
      {
        "question": "Which part of the foot is best for a basic pass?",
        "options": ["Toe", "Inside foot", "Heel", "Laces"],
        "correct": 1,
      },
      {
        "question": "Where should your non-kicking foot be planted?",
        "options": [
          "Behind the ball",
          "Beside the ball",
          "In front of the ball",
          "Far away from the ball"
        ],
        "correct": 1,
      },
      {
        "question": "Where should you look while passing?",
        "options": ["At the sky", "At your target and ball", "At the referee", "At your own feet only"],
        "correct": 1,
      },
      {
        "question": "What is the direction of the follow-through?",
        "options": ["Towards the target", "Across your body", "Stop immediately", "Backwards"],
        "correct": 0,
      },
      {
        "question": "Why keep the pass on the ground?",
        "options": ["It looks cooler", "Easier for teammate to control", "Harder to intercept", "It travels slower"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "2",
    title: "Long Pass Technique",
    category: "Passing",
    image: "",
    video: "https://www.youtube.com/results?search_query=Long+Pass+Technique+Football",
    steps: [
      "Take a short run-up.",
      "Strike the ball with your laces.",
      "Lean back for more height.",
      "Aim for your teammate’s chest or foot.",
    ],
    quiz: [
      {
        "question": "What part of the foot is used for long passes?",
        "options": ["Inside foot", "Laces (Instep)", "Toe", "Heel"],
        "correct": 1,
      },
      {
        "question": "How do you generate height on the ball?",
        "options": ["Lean forward", "Lean back slightly", "Jump", "Close your eyes"],
        "correct": 1,
      },
      {
        "question": "Where should you strike the ball for a lofted pass?",
        "options": ["Top half", "Middle", "Bottom half", "Whatever part you can"],
        "correct": 2,
      },
      {
        "question": "What is a common use for a long pass?",
        "options": ["Short interplay", "Switching play to the other side", "Dribbling", "Tackling"],
        "correct": 1,
      },
      {
        "question": "How should your ankle be when striking?",
        "options": ["Loose and floppy", "Locked and firm", "Twisted", "Relaxed"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "3",
    title: "One-Touch Passing",
    category: "Passing",
    image: "",
    video: "https://www.youtube.com/results?search_query=One+Touch+Passing+Football",
    steps: [
      "Read the game before receiving the ball.",
      "Position your body early.",
      "Use inside of the foot to redirect quickly.",
      "Pass without stopping the ball.",
    ],
    quiz: [
      {
        "question": "What is critical for successful one-touch passing?",
        "options": [
          "Stopping the ball first",
          "Quick decision making before receiving",
          "Kicking with toe",
          "Running fast"
        ],
        "correct": 1,
      },
      {
        "question": "What should your body position be?",
        "options": ["Open to the field", "Back to goal", "Sitting down", "Closed off"],
        "correct": 0,
      },
      {
        "question": "Why use one-touch passing?",
        "options": ["To slow down the game", "To speed up play and beat pressure", "To show off", "To rest"],
        "correct": 1,
      },
      {
        "question": "What is the first action before the ball arrives?",
        "options": ["Scan the field", "Close eyes", "Call for a sub", "Tie shoelaces"],
        "correct": 0,
      },
      {
        "question": "How firm should the pass usually be?",
        "options": ["Very soft", "Firm and crisp", "As hard as possible", "Bouncing"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "4",
    title: "Through Ball Pass",
    category: "Passing",
    image: "",
    video: "https://www.youtube.com/results?search_query=Through+Ball+Pass+Football",
    steps: [
      "Look for a teammate making a run.",
      "Aim between defenders.",
      "Use inside foot for accuracy.",
      "Pass into open space ahead of teammate.",
    ],
    quiz: [
      {
        "question": "A through ball is usually passed into:",
        "options": ["Teammate's feet", "Open space ahead of teammate", "Opponent", "Out of bounds"],
        "correct": 1,
      },
      {
        "question": "When should you play a through ball?",
        "options": ["When teammate is standing still", "When teammate makes a run", "When defending", "At kickoff"],
        "correct": 1,
      },
      {
        "question": "What is the goal of a through ball?",
        "options": ["To keep possession", "To break the defensive line", "To bounce the ball", "To waste time"],
        "correct": 1,
      },
      {
        "question": "What determines the weight of the pass?",
        "options": ["Current weather", "Teammate's speed and distance", "Ball color", "Crowd noise"],
        "correct": 1,
      },
      {
        "question": "Which vision skill is needed?",
        "options": ["Seeing gaps between defenders", "Seeing the goalkeeper only", "Looking at the ball only", "None"],
        "correct": 0,
      },
    ],
  ),

  // ---------------- SHOOTING ----------------
  Tutorial(
    id: "5",
    title: "Power Shot Basics",
    category: "Shooting",
    image: "",
    video: "https://www.youtube.com/results?search_query=Power+Shot+Basics+Football",
    steps: [
      "Approach the ball at a slight angle.",
      "Plant your non-kicking foot beside the ball.",
      "Strike through the center with your laces.",
      "Follow through strongly with hip rotation.",
    ],
    quiz: [
      {
        "question": "What part of the foot is used for a power shot?",
        "options": ["Inside foot", "Laces (Instep)", "Outside foot", "Heel"],
        "correct": 1,
      },
      {
        "question": "How should your ankle be?",
        "options": ["Locked down", "Flexible", "Upwards", "Rotated In"],
        "correct": 0,
      },
      {
        "question": "How do you keep the shot from going over the bar?",
        "options": ["Lean back", "Keep chest over the ball", "Jump", "Close eyes"],
        "correct": 1,
      },
      {
        "question": "Where should you land after shooting?",
        "options": ["On your kicking foot", "On your planting foot", "On both feet", "On your back"],
        "correct": 0,
      },
      {
        "question": "Where is a power shot mostly aimed?",
        "options": ["At the keeper", "Corners of the goal", "The stands", "The post"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "6",
    title: "Finesse Shot",
    category: "Shooting",
    image: "",
    video: "https://www.youtube.com/results?search_query=Finesse+Shot+Technique+Football",
    steps: [
      "Approach the ball from an angle.",
      "Use inside of your foot.",
      "Curl the ball around the keeper.",
    ],
    quiz: [
      {
        "question": "The finesse shot is known for:",
        "options": ["Raw Power", "Curve and placement", "Height", "Unpredictability"],
        "correct": 1,
      },
      {
        "question": "Which part of the foot is used?",
        "options": ["Laces", "Inside foot", "Toe", "Sole"],
        "correct": 1,
      },
      {
        "question": "What body position helps curl the ball?",
        "options": ["Opening up the body", "Closing the body", "Facing backwards", "Leaning far forward"],
        "correct": 0,
      },
      {
        "question": "When is a finesse shot best used?",
        "options": ["From the hallway line", "Inside the box 1v1 or form edge of box", "For goal kicks", "For headers"],
        "correct": 1,
      },
      {
        "question": "What kind of spin does it have?",
        "options": ["Top spin", "Side spin / Curve", "Back spin", "No spin"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "7",
    title: "Low Driven Shot",
    category: "Shooting",
    image: "",
    video: "https://www.youtube.com/results?search_query=Low+Driven+Shot+Football",
    steps: [
      "Strike the ball with laces.",
      "Lean your body slightly forward.",
      "Follow through low to keep the ball down.",
    ],
    quiz: [
      {
        "question": "How do you keep a shot low?",
        "options": ["Lean back", "Lean chest forward over ball", "Use toe", "Jump"],
        "correct": 1,
      },
      {
        "question": "Where do you strike the ball?",
        "options": ["Very bottom", "Middle to top half", "Side", "Top"],
        "correct": 1,
      },
      {
        "question": "Why use a low driven shot?",
        "options": ["Harder for tall keepers to get down quickly", "It looks nice", "Easier to miss", "Goes further"],
        "correct": 0,
      },
      {
        "question": "What is the follow through?",
        "options": ["High", "Low and driven", "To the side", "Backwards"],
        "correct": 1,
      },
      {
        "question": "What part of the foot?",
        "options": ["Laces", "Heel", "Inside", "Outside"],
        "correct": 0,
      },
    ],
  ),

  Tutorial(
    id: "8",
    title: "Chip Shot",
    category: "Shooting",
    image: "",
    video: "https://www.youtube.com/results?search_query=Chip+Shot+Technique+Football",
    steps: [
      "Get closer to the goalkeeper.",
      "Scoop the ball using the front of your foot.",
      "Lift the ball gently over the keeper.",
    ],
    quiz: [
      {
        "question": "When do you use a chip shot?",
        "options": [
          "From far away",
          "When keeper rushes out / is off line",
          "During corners",
          "For penalties only"
        ],
        "correct": 1,
      },
      {
        "question": "How do you strike the ball?",
        "options": ["Smash it", "Scoop/Stab under the ball", "Side foot", "Header"],
        "correct": 1,
      },
      {
        "question": "What is the follow through?",
        "options": ["Long and high", "Short / None", "Round house", "To the ground"],
        "correct": 1,
      },
      {
        "question": "What trajectory do you want?",
        "options": ["Flat", "High arc", "Swerve", "Zig zag"],
        "correct": 1,
      },
      {
        "question": "Does a chip shot need a lot of power?",
        "options": ["Yes, maximum power", "No, it's about touch", "Medium power", "Zero power"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "9",
    title: "Trivela Shot",
    category: "Shooting",
    image: "",
    video: "https://www.youtube.com/results?search_query=Trivela+Shot+Technique+Football",
    steps: [
      "Approach at a slight angle.",
      "Strike using outside of your foot.",
      "Add curl by rotating your hip.",
    ],
    quiz: [
      {
        "question": "Which part of the foot is used for Trivela?",
        "options": ["Inside", "Outside", "Heel", "Sole"],
        "correct": 1,
      },
      {
        "question": "What kind of spin does it create?",
        "options": ["Inside curl", "Outside curl", "Top spin", "No spin"],
        "correct": 1,
      },
      {
        "question": "When might you use a Trivela?",
        "options": ["When ball is on wrong foot / angle", "Always", "Never", "For headers"],
        "correct": 0,
      },
      {
        "question": "What movement adds the power?",
        "options": ["Toe flick", "Hip rotation across body", "Knee bend", "Head movement"],
        "correct": 1,
      },
      {
        "question": "Who is famous for the Trivela?",
        "options": ["Ricardo Quaresma", "A Goalkeeper", "A Referee", "No one"],
        "correct": 0,
      },
    ],
  ),

  // ---------------- DRIBBLING ----------------
  Tutorial(
    id: "10",
    title: "Close Control Dribbling",
    category: "Dribbling",
    image: "",
    video: "https://www.youtube.com/results?search_query=Close+Control+Dribbling+Football",
    steps: [
      "Keep the ball close.",
      "Use small touches.",
      "Look up often to scan surroundings.",
    ],
    quiz: [
      {
        "question": "What helps maintain close control?",
        "options": ["Hard touches", "Soft, frequent touches", "Standing still", "Running away"],
        "correct": 1,
      },
      {
        "question": "What should be your center of gravity?",
        "options": ["High", "Low", "Leaning back", "Lying down"],
        "correct": 1,
      },
      {
        "question": "Why look up?",
        "options": ["To see the sky", "To scan for space and teammates", "To look at feet", "To close eyes"],
        "correct": 1,
      },
      {
        "question": "Which part of the foot can be used?",
        "options": ["Inside only", "Outside only", "All parts (Inside, Outside, Sole, Laces)", "Knee"],
        "correct": 2,
      },
      {
        "question": "How can arms help?",
        "options": ["They don't", "For balance and shielding", "Waving at crowd", "For touching ball"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "11",
    title: "Step Over",
    category: "Dribbling",
    image: "",
    video: "https://www.youtube.com/results?search_query=Step+Over+Football+Skill",
    steps: [
      "Move your foot around the ball.",
      "Fake direction with your shoulders.",
      "Explode into the opposite space.",
    ],
    quiz: [
      {
        "question": "What is the motion of the foot?",
        "options": ["Inside to Outside around ball", "Kick the ball", "Step on ball", "Jump over ball"],
        "correct": 0,
      },
      {
        "question": "What is the purpose of a step over?",
        "options": ["To trip over", "To fake the defender", "To stop the ball", "To pass"],
        "correct": 1,
      },
      {
        "question": "What do you do after the step?",
        "options": ["Stop", "Accelerate in opposite direction", "Do another one", "Sit down"],
        "correct": 1,
      },
      {
        "question": "What helps sell the fake?",
        "options": ["Smiling", "Dropping the shoulder", "Yelling", "Closing eyes"],
        "correct": 1,
      },
      {
        "question": "How close should you be to the defender?",
        "options": ["Touching them", "A few yards away (not too close)", "Across the field", "Behind them"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "12",
    title: "La Croqueta",
    category: "Dribbling",
    image: "",
    video: "https://www.youtube.com/results?search_query=La+Croqueta+Football+Skill",
    steps: [
      "Shift the ball sideways with inside foot.",
      "Move quickly past defender.",
    ],
    quiz: [
      {
        "question": "La Croqueta mainly uses:",
        "options": ["Outside foot", "Inside to Inside foot", "Heel", "Sole"],
        "correct": 1,
      },
      {
        "question": "What is the direction of the ball?",
        "options": ["Backwards", "Sideways then forward", "Upwards", "In circles"],
        "correct": 1,
      },
      {
        "question": "Who is famous for using this move?",
        "options": ["Andrés Iniesta", "A Goalkeeper", "A Defender", "Referee"],
        "correct": 0,
      },
      {
        "question": "When is it effective?",
        "options": ["When defender lunges in", "When defender is running away", "At kickoff", "When alone"],
        "correct": 0,
      },
      {
        "question": "Is speed important?",
        "options": ["No", "Yes, quick shifting is key", "Slow is better", "Doesn't matter"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "13",
    title: "Body Feint",
    category: "Dribbling",
    image: "",
    video: "https://www.youtube.com/results?search_query=Body+Feint+Football+Skill",
    steps: [
      "Drop your shoulder.",
      "Fake movement in one direction.",
      "Accelerate in opposite direction.",
    ],
    quiz: [
      {
        "question": "What sells a body feint?",
        "options": ["Fast running", "Shoulder drop / Body moment", "Standing still", "Touching the ball"],
        "correct": 1,
      },
      {
        "question": "Do you touch the ball during the feint?",
        "options": ["Yes, kick it hard", "No, move body without touching ball first", "Hold it", "Head it"],
        "correct": 1,
      },
      {
        "question": "What happens after the feint?",
        "options": ["You stop", "You accelerate away", "You fall down", "You pass back"],
        "correct": 1,
      },
      {
        "question": "Who uses body feints?",
        "options": ["Only Messi", "All great dribblers", "Only defenders", "Goalkeepers only"],
        "correct": 1,
      },
      {
        "question": "Why is balance important?",
        "options": ["To look good", "To change direction quickly", "To stay tall", "To jump high"],
        "correct": 1,
      },
    ],
  ),

  // ---------------- FITNESS ----------------
  Tutorial(
    id: "14",
    title: "Fitness Warm-Up",
    category: "Fitness",
    image: "",
    video: "https://www.youtube.com/results?search_query=Football+Fitness+Warm+Up",
    steps: [
      "Jog lightly for 3 minutes.",
      "Do dynamic stretches.",
      "Perform high knees and butt kicks.",
    ],
    quiz: [
      {
        "question": "Warm-ups should be:",
        "options": ["Static stretching", "Dynamic and progressive", "Skipped", "Sprinting only"],
        "correct": 1,
      },
      {
        "question": "How long should a good warm-up be?",
        "options": ["1 minute", "10-20 minutes", "1 hour", "0 minutes"],
        "correct": 1,
      },
      {
        "question": "What is a dynamic stretch?",
        "options": ["Sitting still", "Stretching while moving", "Sleeping", "Eating"],
        "correct": 1,
      },
      {
        "question": "Why warm up?",
        "options": ["To get tired", "To prevent injury and prepare body", "To waste time", "To look busy"],
        "correct": 1,
      },
      {
        "question": "What comes after jogging?",
        "options": ["Sprinting immediately", "Dynamic movements / Activations", "Sitting", "Game time"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "15",
    title: "Agility Ladder Drill",
    category: "Fitness",
    image: "",
    video: "https://www.youtube.com/results?search_query=Agility+Ladder+Drills+Football",
    steps: [
      "Do quick one-step runs.",
      "Place two feet in each square.",
      "Use side shuffles too.",
    ],
    quiz: [
      {
        "question": "Agility ladders improve:",
        "options": ["Shooting power", "Footwork and coordination", "Goalkeeping hands", "Headers"],
        "correct": 1,
      },
      {
        "question": "How should your feet contact the ground?",
        "options": ["Flat footed", "On the balls of feet (toes)", "Heels only", "Side of foot"],
        "correct": 1,
      },
      {
        "question": "What should your arms do?",
        "options": ["Hang by side", "Pump in rhythm with legs", "Hold the ball", "Crossed"],
        "correct": 1,
      },
      {
        "question": "Where should you look eventually?",
        "options": ["At feet", "Up / Forward", "Behind you", "Closed eyes"],
        "correct": 1,
      },
      {
        "question": "Common drill name?",
        "options": ["Icky Shuffle", "Slow Walk", "Big Jump", "Sitting"],
        "correct": 0,
      },
    ],
  ),

  Tutorial(
    id: "16",
    title: "Sprint Training",
    category: "Fitness",
    image: "",
    video: "https://www.youtube.com/results?search_query=Sprint+Training+Football",
    steps: [
      "Sprint 20 meters 10 times.",
      "Rest 30 seconds between reps.",
      "Focus on explosive starts.",
    ],
    quiz: [
      {
        "question": "What improves explosive speed?",
        "options": ["Jogging", "Max effort sprints", "Stretching", "Walking"],
        "correct": 1,
      },
      {
        "question": "Is rest important between sprints?",
        "options": ["No, keep running", "Yes, for full recovery to maintain speed", "Maybe", "Never"],
        "correct": 1,
      },
      {
        "question": "What mechanic is key for speed?",
        "options": ["Knee drive", "Looking down", "Arms straight", "Heel strike"],
        "correct": 0,
      },
      {
        "question": "How long are football sprints typically?",
        "options": ["100m", "10-30m (Short bursts)", "1km", "Marathon"],
        "correct": 1,
      },
      {
        "question": "Should you train speed every day?",
        "options": ["Yes", "No, requires recovery (CNS)", "Twice a day", "Never"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "17",
    title: "Endurance Running",
    category: "Fitness",
    image: "",
    video: "https://www.youtube.com/results?search_query=Endurance+Running+Football",
    steps: [
      "Run 2 km at steady pace.",
      "Maintain breathing rhythm.",
      "Increase distance weekly.",
    ],
    quiz: [
      {
        "question": "Which drill builds soccer stamina?",
        "options": ["1 rep max lift", "Interval training / Fartlek", "Sitting", "Sprinting once"],
        "correct": 1,
      },
      {
        "question": "What is important during a run?",
        "options": ["Holding breath", "Rhythmic breathing", "Talking constantly", "Screaming"],
        "correct": 1,
      },
      {
        "question": "How to increase endurance?",
        "options": ["Stop training", "Progressive overload (Distance/Intensity)", "Eat more", "Sleep only"],
        "correct": 1,
      },
      {
        "question": "Why is hydration important?",
        "options": ["It isn't", "Replenish fluids lost to sweat", "Tastes good", "To be heavy"],
        "correct": 1,
      },
      {
        "question": "What is 'Interval Training'?",
        "options": ["Running slowly forever", "Alternating high and low intensity", "Running backwards", "Walking"],
        "correct": 1,
      },
    ],
  ),
];
