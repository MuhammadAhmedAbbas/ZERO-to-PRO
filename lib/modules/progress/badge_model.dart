class BadgeModel {
  final String id;
  final String name;
  final String description;
  final String iconPath; // Use asset path or icon code
  final String? unlockedAt;

  BadgeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.iconPath,
    this.unlockedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'badgeId': id, // Map to badgeId column
      'name': name,
      'description': description,
      'iconPath': iconPath,
      'unlockedAt': unlockedAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory BadgeModel.fromMap(Map<String, dynamic> map) {
    return BadgeModel(
      id: map['badgeId'],
      name: map['name'],
      description: map['description'],
      iconPath: map['iconPath'],
      unlockedAt: map['unlockedAt'],
    );
  }
}
