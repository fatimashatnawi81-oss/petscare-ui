class CareTask {
  final String id;
  final String title;
  final String category;
  final String? petName;
  final DateTime dueAt;
  final String status; // pending, overdue, done, cancelled
  final int occurrence;

  CareTask({
    required this.id,
    required this.title,
    required this.category,
    this.petName,
    required this.dueAt,
    required this.status,
    required this.occurrence,
  });

  factory CareTask.fromJson(Map<String, dynamic> json) {
    return CareTask(
      id: json['id'] ?? '',
      title: json['title'] ?? 'مهمة بدون عنوان',
      category: json['category'] ?? 'عام',
      petName: json['petName'],
      dueAt: DateTime.parse(json['dueAt'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'pending',
      occurrence: json['occurrence'] ?? 0,
    );
  }
}
