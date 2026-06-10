import 'package:equatable/equatable.dart';
import 'package:fairmark/features/student/data/models/assignment_model.dart';
import 'package:fairmark/features/student/data/models/student_model.dart';
import 'package:fairmark/features/student/data/models/submission_model.dart';

class StudentState extends Equatable {
  final bool isLoading;
  final String? error;
  final List<StudentAssignmentModel> assignments;
  final List<StudentAssignmentModel> exams;
  final List<StudentAssignmentModel> gradedAssignments; 

  final int pendingAssignments;
  final int upcomingExams;
  final int totalResults; 
  final int passedResults; 
  final int failedResults; 
  final StudentProfileModel? profile;

  const StudentState({
    this.isLoading = false,
    this.error,
    this.assignments = const [],
    this.exams = const [],
    this.gradedAssignments = const [], 

    this.pendingAssignments = 0,
    this.upcomingExams = 0,
    this.totalResults = 0, 
    this.passedResults = 0, 
    this.failedResults = 0, 
    this.profile,
  });

  StudentState copyWith({
    bool? isLoading,
    String? error,
    List<StudentAssignmentModel>? assignments,
    List<StudentAssignmentModel>? exams,
    List<StudentAssignmentModel>? gradedAssignments, 
    int? pendingAssignments,
    int? upcomingExams,
    int? totalResults, 
    int? passedResults, 
    int? failedResults,
    StudentProfileModel? profile,
  }) {
    return StudentState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      assignments: assignments ?? this.assignments,
      exams: exams ?? this.exams,
      gradedAssignments: gradedAssignments ?? this.gradedAssignments,
      pendingAssignments: pendingAssignments ?? this.pendingAssignments,
      upcomingExams: upcomingExams ?? this.upcomingExams,
      totalResults: totalResults ?? this.totalResults,
      passedResults: passedResults ?? this.passedResults,
      failedResults: failedResults ?? this.failedResults,
      profile: profile ?? this.profile,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    error,
    assignments,
    exams,
    gradedAssignments,
    pendingAssignments,
    upcomingExams,
    totalResults,
    passedResults,
    failedResults,
    profile,
  ];
}

class StudentReviewLoaded extends StudentState {
  final StudentSubmissionReviewModel review;
  StudentReviewLoaded(this.review);
}

class StudentLoading extends StudentState {}

class StudentError extends StudentState {
  final String message;
  const StudentError(this.message);
}

