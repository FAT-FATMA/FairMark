class StudentProfileModel {
  final String name;
  final String email;
  final String role;
  final List<String> courses;
  final int examsTaken;
  final int passed;
  final int failed;

  StudentProfileModel({
    required this.name,
    required this.email,
    required this.role,
    required this.courses,
    required this.examsTaken,
    required this.passed,
    required this.failed,
  });

  StudentProfileModel copyWith({
    String? name,
    String? email,
    String? role,
    List<String>? courses,
    int? examsTaken,
    int? passed,
    int? failed,
  }) {
    return StudentProfileModel(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      courses: courses ?? this.courses,
      examsTaken: examsTaken ?? this.examsTaken,
      passed: passed ?? this.passed,
      failed: failed ?? this.failed,
    );
  }

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      name: json['user']?['name'] ?? '',
      email: json['user']?['email'] ?? '',
      role: json['user']?['role'] ?? '',
      courses: List<String>.from(json['courses'] ?? []),
      examsTaken: json['stats']?['examsTaken'] ?? 0,
      passed: json['stats']?['passed'] ?? 0,
      failed: json['stats']?['failed'] ?? 0,
    );
  }
}
