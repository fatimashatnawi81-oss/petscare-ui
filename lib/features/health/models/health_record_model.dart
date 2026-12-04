class HealthRecord {
  final String id;
  final String petId;
  final String type;
  final String title;
  final DateTime occurredAt;
  final DateTime? nextDueAt;
  final String? notes;
  final String? veterinarian;
  final double? weightKg;

  HealthRecord({
    required this.id,
    required this.petId,
    required this.type,
    required this.title,
    required this.occurredAt,
    this.nextDueAt,
    this.notes,
    this.veterinarian,
    this.weightKg,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['id'] ?? '',
      petId: json['petId'] ?? '',
      type: json['type'] ?? 'general',
      title: json['title'] ?? 'بدون عنوان',
      occurredAt: DateTime.parse(
          json['occurredAt'] ?? DateTime.now().toIso8601String()),
      nextDueAt:
          json['nextDueAt'] != null ? DateTime.parse(json['nextDueAt']) : null,
      notes: json['notes'],
      veterinarian: json['veterinarian'],
      weightKg: json['weightKg'] != null
          ? (json['weightKg'] as num).toDouble()
          : null,
    );
  }
}
