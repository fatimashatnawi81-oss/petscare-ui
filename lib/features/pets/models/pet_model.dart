class Pet {
  final String id;
  final String name;
  final String type;
  final String? breed;
  final String? birthDate;
  final double? weightKg;
  final String? photoUrl;

  Pet({
    required this.id,
    required this.name,
    required this.type,
    this.breed,
    this.birthDate,
    this.weightKg,
    this.photoUrl,
  });

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] ?? '',
      name: json['name'] ?? 'بدون اسم',
      type: json['type'] ?? 'غير محدد',
      breed: json['breed'],
      birthDate: json['birthDate'],
      weightKg: json['weightKg'] != null
          ? (json['weightKg'] as num).toDouble()
          : null,
      photoUrl: json['photoUrl'],
    );
  }
}
