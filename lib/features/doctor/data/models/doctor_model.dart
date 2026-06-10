class DoctorProfileModel {

  final String id;
  final String name;
  final String email;
  final String role;
  final String department;

  final int activeExams;
  final int assignments;
  final int pendingGrading;

  final List<String> courses;

  DoctorProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.activeExams,
    required this.assignments,
    required this.pendingGrading,
    required this.courses,
  });

  factory DoctorProfileModel.fromJson(
    Map<String, dynamic> json,
  ) {

    final user = json["user"] ?? {};

    final stats = json["stats"] ?? {};

    return DoctorProfileModel(

      id: (user["id"] ?? "").toString(),

      name: (user["name"] ?? "").toString(),

      email: (user["email"] ?? "").toString(),

      role: (user["role"] ?? "").toString(),

      department:
          (user["department"] ?? "").toString(),

      activeExams:
          (stats["activeExams"] ?? 0).toInt(),

      assignments:
          (stats["assignments"] ?? 0).toInt(),

      pendingGrading:
          (stats["pendingGrading"] ?? 0).toInt(),

      courses:
          List<String>.from(json["courses"] ?? []),
    );
  }
}