import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:fairmark/features/doctor/data/models/doctor_model.dart';
import 'package:fairmark/features/doctor/data/models/submission_model.dart';
import 'package:fairmark/features/doctor/data/models/submission_review_model.dart';

abstract class DoctorState {}

class DoctorInitial extends DoctorState {}

class DoctorLoading extends DoctorState {}

class DoctorLoaded extends DoctorState {
  final List assignments;
  final int pending;
  final int active;

  DoctorLoaded({
    required this.assignments,
    required this.pending,
    required this.active,
  });
}

class DoctorError extends DoctorState {
  final String message;
  DoctorError(this.message);
}

class DoctorUploading extends DoctorState {}

class DoctorUploadSuccess extends DoctorState {}

class DoctorProfileLoaded extends DoctorState {
  final DoctorProfileModel profile;

  DoctorProfileLoaded(this.profile);
}

class DoctorSubmissionsLoaded extends DoctorState {
  final List<SubmissionModel> submissions;
  DoctorSubmissionsLoaded(this.submissions);
}

class DoctorPublishSuccess extends DoctorState {}

class DoctorResultsLoaded extends DoctorState {
  final List<AssignmentModel> results;
  DoctorResultsLoaded(this.results);
}

class DoctorResultsDetailsLoaded extends DoctorState {
  final Map<String, dynamic> details;
  DoctorResultsDetailsLoaded(this.details);
}
class DoctorMaterialUploadSuccess extends DoctorState {}
class DoctorReviewLoaded extends DoctorState {
  final SubmissionReviewModel review;
  DoctorReviewLoaded(this.review);
}

