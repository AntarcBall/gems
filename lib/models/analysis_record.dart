class AnalysisRecord {
  final int? id;
  final String query;
  final String answer;
  final DateTime createdAt;
  final String? source;

  AnalysisRecord({
    this.id,
    required this.query,
    required this.answer,
    required this.createdAt,
    this.source,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'query': query,
      'answer': answer,
      'createdAt': createdAt.toIso8601String(),
      'source': source,
    };
  }

  factory AnalysisRecord.fromMap(Map<String, dynamic> map) {
    return AnalysisRecord(
      id: map['id'] as int?,
      query: map['query'] as String,
      answer: map['answer'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      source: map['source'] as String?,
    );
  }
}
