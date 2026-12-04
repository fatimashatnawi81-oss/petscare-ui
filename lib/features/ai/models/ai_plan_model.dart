class AiPlan {
  final String id;
  final String petId;
  final String status;
  final String model;
  final List<dynamic> suggestions;
  final DateTime? approvedAt;
  final DateTime createdAt;

  AiPlan({
    required this.id,
    required this.petId,
    required this.status,
    required this.model,
    required this.suggestions,
    this.approvedAt,
    required this.createdAt,
  });

  factory AiPlan.fromJson(Map<String, dynamic> json) {
    return AiPlan(
      id: json['id'] ?? '',
      petId: json['petId'] ?? '',
      status: json['status'] ?? 'draft',
      model: json['model'] ?? 'AI',
      suggestions: json['suggestions'] ?? [],
      approvedAt: json['approvedAt'] != null
          ? DateTime.parse(json['approvedAt'])
          : null,
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
