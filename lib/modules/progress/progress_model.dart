
class ProgressModel {
  final String category;
  final int completed;
  final int total;
  final int beginnerCompleted;
  final int intermediateCompleted;
  final int advancedCompleted;

  ProgressModel({
    required this.category,
    required this.completed,
    required this.total,
    this.beginnerCompleted = 0,
    this.intermediateCompleted = 0,
    this.advancedCompleted = 0,
  });

  double get percentage => total == 0 ? 0 : (completed / total) * 100;

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'completed': completed,
      'total': total,
      'beginnerCompleted': beginnerCompleted,
      'intermediateCompleted': intermediateCompleted,
      'advancedCompleted': advancedCompleted,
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






