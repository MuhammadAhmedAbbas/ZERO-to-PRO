class Tutorial {
  final String id;
  final String title;
  final String category;
  final String image;
  final String video;
  final List<String> steps;
  final List<Map<String, dynamic>> quiz;

  Tutorial({
    required this.id,
    required this.title,
    required this.category,
    required this.image,
    required this.video,
    required this.steps,
    required this.quiz,
  });
}
