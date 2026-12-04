class QrProfile {
  final String url;
  final String qrDataUrl; // صورة الـ QR بصيغة Base64

  QrProfile({required this.url, required this.qrDataUrl});

  factory QrProfile.fromJson(Map<String, dynamic> json) {
    return QrProfile(
      url: json['url'] ?? '',
      qrDataUrl: json['qrDataUrl'] ?? '',
    );
  }
}
