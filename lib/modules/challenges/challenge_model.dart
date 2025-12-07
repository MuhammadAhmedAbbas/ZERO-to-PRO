class ChallengeModel {
  final int? id;
  final String title;
  final String description;
  final bool isCompleted;
  final int rewardPoints;
  final String type; // 'daily' or 'weekly'
  final String? createdAt;

  ChallengeModel({
    this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.rewardPoints = 0,
    required this.type,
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
      'createdAt': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory ChallengeModel.fromMap(Map<String, dynamic> map) {
    return ChallengeModel(
      id: map['id'],
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      isCompleted: (map['isCompleted'] ?? 0) == 1,
      rewardPoints: map['rewardPoints'] ?? 0,
      type: map['type'] ?? 'daily',
      createdAt: map['createdAt'],
    );
  }

  ChallengeModel copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    int? rewardPoints,
    String? type,
    String? createdAt,
  }) {
    return ChallengeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}






