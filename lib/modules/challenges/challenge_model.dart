class ChallengeModel {
  final int? id;
  final String title;
  final String description;
  final bool isCompleted;
  final int rewardPoints;
  final String type; // 'daily', 'weekly', 'ar', 'level', 'time'
  final String? category; // 'dribbling', 'passing', etc.
  final int? targetLevel;
  final int? targetScore;
  final int? timeLimit; // in seconds
  final String? expiryDate;
  final String? createdAt;

  ChallengeModel({
    this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.rewardPoints = 0,
    required this.type,
    this.category,
    this.targetLevel,
    this.targetScore,
    this.timeLimit,
    this.expiryDate,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'rewardPoints': rewardPoints,
      'type': type,
      'category': category,
      'targetLevel': targetLevel,
      'targetScore': targetScore,
      'timeLimit': timeLimit,
      'expiryDate': expiryDate,
      'createdAt': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory ChallengeModel.fromMap(Map<String, dynamic> map) {
    return ChallengeModel(
      id: map['id'], // Supabase ID is int
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      isCompleted: map['is_completed'] == true || map['isCompleted'] == 1, // Handle Supabase bool or SQLite int
      rewardPoints: map['reward_points'] ?? map['rewardPoints'] ?? 0,
      type: map['type'] ?? 'daily',
      category: map['category'],
      targetLevel: map['target_level'] ?? map['targetLevel'],
      targetScore: map['target_score'] ?? map['targetScore'],
      timeLimit: map['time_limit'] ?? map['timeLimit'],
      expiryDate: map['expiry_date'] ?? map['expiryDate'],
      createdAt: map['created_at'] ?? map['createdAt'],
    );
  }

  ChallengeModel copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    int? rewardPoints,
    String? type,
    String? category,
    int? targetLevel,
    int? targetScore,
    int? timeLimit,
    String? expiryDate,
    String? createdAt,
  }) {
    return ChallengeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      type: type ?? this.type,
      category: category ?? this.category,
      targetLevel: targetLevel ?? this.targetLevel,
      targetScore: targetScore ?? this.targetScore,
      timeLimit: timeLimit ?? this.timeLimit,
      expiryDate: expiryDate ?? this.expiryDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}






