class SubmissionModel {
  final String id;
  final String studentName;
  final String studentEmail;
  final String studentId;
  final String status;
  final double? score;
  final double? similarity;

  SubmissionModel({
    required this.id,
    required this.studentName,
    required this.studentEmail,
    required this.studentId,
    required this.status,
    this.score,
    this.similarity,
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    return SubmissionModel(
      id: json['submissionId'] ?? json['_id'] ?? '',
      studentName: json['studentName'] ?? json['studentEmail'] ?? 'Unknown',
      studentEmail: json['studentEmail'] ?? '',
      studentId: json['studentId'] ?? '',
      status: json['status'] ?? 'submitted',
      score: (json['score'] as num?)?.toDouble(),
      similarity: (json['similarity'] as num?)?.toDouble(),
    );
  }
}
