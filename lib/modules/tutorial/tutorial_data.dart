import 'tutorial_model.dart';

List<Tutorial> tutorialsData = [
  // ---------------- PASSING ----------------
  Tutorial(
    id: "1",
    title: "Basic Passing Technique",
    category: "Passing",
    image: "",
    video: "",
    steps: [
      "Stand with feet shoulder-width apart.",
      "Plant your non-kicking foot beside the ball.",
      "Strike the ball with the inside of your foot.",
      "Follow through toward your target.",
    ],
    quiz: [
      {
        "question": "Which part of the foot is best for passing?",
        "options": ["Toe", "Inside foot", "Heel"],
        "correct": 1,
      },
      {
        "question": "Where should your non-kicking foot be?",
        "options": [
          "Behind the ball",
          "Beside the ball",
          "In front of the ball",
        ],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "2",
    title: "Long Pass Technique",
    category: "Passing",
    image: "",
    video: "",
    steps: [
      "Take a short run-up.",
      "Strike the ball with your laces.",
      "Lean back for more height.",
      "Aim for your teammate’s chest or foot.",
    ],
    quiz: [
      {
        "question": "What part of the foot is used for long passes?",
        "options": ["Inside foot", "Laces", "Toe"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "3",
    title: "One-Touch Passing",
    category: "Passing",
    image: "",
    video: "",
    steps: [
      "Read the game before receiving the ball.",
      "Position your body early.",
      "Use inside of the foot to redirect quickly.",
      "Pass without stopping the ball.",
    ],
    quiz: [
      {
        "question": "What is important in one-touch passing?",
        "options": [
          "Stopping the ball first",
          "Quick decision making",
          "Kicking with toe",
        ],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "4",
    title: "Through Ball Pass",
    category: "Passing",
    image: "",
    video: "",
    steps: [
      "Look for a teammate making a run.",
      "Aim between defenders.",
      "Use inside foot for accuracy.",
      "Pass into open space ahead of teammate.",
    ],
    quiz: [
      {
        "question": "A through ball is usually passed into:",
        "options": ["Teammate’s feet", "Open space", "Opponent"],
        "correct": 1,
      },
    ],
  ),

  // ---------------- SHOOTING ----------------
  Tutorial(
    id: "5",
    title: "Power Shot Basics",
    category: "Shooting",
    image: "",
    video: "",
    steps: [
      "Approach the ball at a slight angle.",
      "Plant your non-kicking foot beside the ball.",
      "Strike through the center with your laces.",
      "Follow through strongly with hip rotation.",
    ],
    quiz: [
      {
        "question": "What part of the foot is used for a power shot?",
        "options": ["Inside foot", "Laces", "Outside foot"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "6",
    title: "Finesse Shot",
    category: "Shooting",
    image: "",
    video: "",
    steps: [
      "Approach the ball from an angle.",
      "Use inside of your foot.",
      "Curl the ball around the keeper.",
    ],
    quiz: [
      {
        "question": "The finesse shot is known for:",
        "options": ["Power", "Curve", "Height"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "7",
    title: "Low Driven Shot",
    category: "Shooting",
    image: "",
    video: "",
    steps: [
      "Strike the ball with laces.",
      "Lean your body slightly forward.",
      "Follow through low to keep the ball down.",
    ],
    quiz: [
      {
        "question": "How do you keep a shot low?",
        "options": ["Lean back", "Lean forward", "Use toe"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "8",
    title: "Chip Shot",
    category: "Shooting",
    image: "",
    video: "",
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
          "When close to goalkeeper",
          "During corners",
        ],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "9",
    title: "Trivela Shot",
    category: "Shooting",
    image: "",
    video: "",
    steps: [
      "Approach at a slight angle.",
      "Strike using outside of your foot.",
      "Add curl by rotating your hip.",
    ],
    quiz: [
      {
        "question": "Which part of the foot is used for Trivela?",
        "options": ["Inside", "Outside", "Heel"],
        "correct": 1,
      },
    ],
  ),

  // ---------------- DRIBBLING ----------------
  Tutorial(
    id: "10",
    title: "Close Control Dribbling",
    category: "Dribbling",
    image: "",
    video: "",
    steps: [
      "Keep the ball close.",
      "Use small touches.",
      "Look up often to scan surroundings.",
    ],
    quiz: [
      {
        "question": "What helps maintain close control?",
        "options": ["Hard touches", "Soft touches", "Standing still"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "11",
    title: "Step Over",
    category: "Dribbling",
    image: "",
    video: "",
    steps: [
      "Move your foot around the ball.",
      "Fake direction with your shoulders.",
      "Explode into the opposite space.",
    ],
    quiz: [
      {
        "question": "A good step-over requires:",
        "options": ["Speed", "Fake movement", "Toe poke"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "12",
    title: "La Croqueta",
    category: "Dribbling",
    image: "",
    video: "",
    steps: [
      "Shift the ball sideways with inside foot.",
      "Move quickly past defender.",
    ],
    quiz: [
      {
        "question": "La Croqueta mainly uses:",
        "options": ["Outside foot", "Inside foot", "Heel"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "13",
    title: "Body Feint",
    category: "Dribbling",
    image: "",
    video: "",
    steps: [
      "Drop your shoulder.",
      "Fake movement in one direction.",
      "Accelerate in opposite direction.",
    ],
    quiz: [
      {
        "question": "What sells a body feint?",
        "options": ["Fast running", "Shoulder movement", "Standing still"],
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
    video: "",
    steps: [
      "Jog lightly for 3 minutes.",
      "Do dynamic stretches.",
      "Perform high knees and butt kicks.",
    ],
    quiz: [
      {
        "question": "Warm-ups should be:",
        "options": ["Fast", "Dynamic", "Skipped"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "15",
    title: "Agility Ladder Drill",
    category: "Fitness",
    image: "",
    video: "",
    steps: [
      "Do quick one-step runs.",
      "Place two feet in each square.",
      "Use side shuffles too.",
    ],
    quiz: [
      {
        "question": "Agility ladders improve:",
        "options": ["Shooting", "Footwork", "Goalkeeping"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "16",
    title: "Sprint Training",
    category: "Fitness",
    image: "",
    video: "",
    steps: [
      "Sprint 20 meters 10 times.",
      "Rest 30 seconds between reps.",
      "Focus on explosive starts.",
    ],
    quiz: [
      {
        "question": "What improves explosive speed?",
        "options": ["Jogging", "Sprinting", "Stretching"],
        "correct": 1,
      },
    ],
  ),

  Tutorial(
    id: "17",
    title: "Endurance Running",
    category: "Fitness",
    image: "",
    video: "",
    steps: [
      "Run 2 km at steady pace.",
      "Maintain breathing rhythm.",
      "Increase distance weekly.",
    ],
    quiz: [
      {
        "question": "Which drill builds stamina?",
        "options": ["Short sprints", "Long steady runs", "Resting"],
        "correct": 1,
      },
    ],
  ),
];
