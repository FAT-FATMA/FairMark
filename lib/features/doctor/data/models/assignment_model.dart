class AssignmentModel {
  final String id;
  final String title;
  final String description;
  final String kind;

  final int attemptedCount;
  final int graded;
  final int pending;

  final String status;

  final DateTime dueDate;

  final int totalMark;

  AssignmentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.kind,
    required this.attemptedCount,
    required this.graded,
    required this.pending,
    required this.status,
    required this.dueDate,
    required this.totalMark,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    final dueDate = DateTime.parse(
      (json["dueDate"] ?? DateTime.now().toIso8601String()).toString(),
    );

    final bool isClosed = DateTime.now().isAfter(dueDate);

    return AssignmentModel(
      id: (json["assignmentId"] ?? json["_id"] ?? "").toString(),

      title: (json["title"] ?? "").toString(),

      description: (json["description"] ?? "").toString(),

      kind: (json["type"] ?? json["kind"] ?? "assignment").toString(),

      attemptedCount: (json["attemptedCount"] ?? 0).toInt(),
      graded: (json["submissions"]?["graded"] ?? 0).toInt(),

      pending: (json["submissions"]?["pending"] ?? 0).toInt(),

      status: (json["status"] ?? (isClosed ? "closed" : "open")).toString(),

      dueDate: dueDate,

      totalMark: (json["totalMark"] ?? 0).toInt(),
    );
  }
}
