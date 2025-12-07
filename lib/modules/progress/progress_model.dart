class ProgressModel {
  final String category;
  final int completed;
  final int total;

  ProgressModel({
    required this.category,
    required this.completed,
    required this.total,
  });

  double get percentage => total > 0 ? (completed / total) * 100 : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'completed': completed,
      'total': total,
    };
  }

  factory ProgressModel.fromMap(Map<String, dynamic> map) {
    return ProgressModel(
      category: map['category'] ?? '',
      completed: map['completed'] ?? 0,
      total: map['total'] ?? 0,
    );
  }
}






