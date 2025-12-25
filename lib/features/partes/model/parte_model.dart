class Parte {
  final int id;
  final String date;
  final bool approved;
  
  final bool verify;

  Parte({required this.id, required this.date, required this.approved, required this.verify});

  factory Parte.fromJson(Map<String, dynamic> json) {
    return Parte(
      id: json['id'],
      date: json['date'],
      approved: json['approved'],
      verify: json['verify'] ?? '',
    );
  }
  Parte copyWith({
    int? id,
    String? date,
    bool? approved,
    bool? verify,
  }) {
    return Parte(
      id: id ?? this.id,
      date: date ?? this.date,
      approved: approved ?? this.approved,
      verify: verify ?? this.verify,
    );
  }
}
