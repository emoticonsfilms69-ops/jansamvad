class CaseRecord {
  const CaseRecord({
    required this.id,
    required this.citizenName,
    required this.village,
    required this.issue,
    required this.category,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String citizenName;
  final String village;
  final String issue;
  final String category;
  final String status;
  final DateTime createdAt;

  factory CaseRecord.fromJson(Map<String, dynamic> json) => CaseRecord(
        id: json['id'] as String,
        citizenName: json['citizen_name'] as String,
        village: json['village'] as String,
        issue: json['issue'] as String,
        category: json['category'] as String,
        status: json['status'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
