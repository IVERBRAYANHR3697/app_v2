class StaffPdf {
  final String id;
  final String text;

  StaffPdf({required this.id, required this.text});

  factory StaffPdf.fromJson(Map<String, dynamic> json) {
    return StaffPdf(
      id: json['id'] ?? '',
      text: json['text'] ?? '',
    );
  }
}
