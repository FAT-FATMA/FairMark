class StudentAssignmentModel {
  final String id;

  final String title;

  final DateTime dueDate;

  final int totalMark;

  final String status;

  final String action;

  final int? score;

  final int? similarity;
   final String? submissionId; 

  StudentAssignmentModel({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.totalMark,
    required this.status,
    required this.action,
    this.score,
    this.similarity,
    this.submissionId,
  });

  factory StudentAssignmentModel.fromJson(Map<String, dynamic> json) {
    print("PARSING: ${json['title']} - score: ${json['score']}");

    return StudentAssignmentModel(
      id: (json['_id'] ?? json['assignmentId'] ?? json['examId'] ?? '')
          .toString(),
      submissionId: (json['submissionId'] ?? json['submission_id'])?.toString(),
      title: (json['title'] ?? '').toString(),
      dueDate: DateTime.parse(json['dueDate']),
      totalMark: (json['totalMark'] ?? 0).toInt(),
      status: (json['status'] ?? 'not_submitted').toString(),
      action: (json['action'] ?? '').toString(),
      score:
          (json['score'] as num?)?.toInt() ??
          (json['result']?['score'] as num?)?.toInt(),
      similarity:
          (json['similarity'] as num?)?.toInt() ??
          (json['result']?['similarity'] as num?)?.toInt(),
    );
  }
}
