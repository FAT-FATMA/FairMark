
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/doctor_repository.dart';

import 'doctor_state.dart';

class DoctorCubit extends Cubit<DoctorState> {
  final DoctorRepository repository;

  DoctorCubit(this.repository) : super(DoctorInitial());

  /// =========================
  /// LOAD ASSIGNMENTS
  /// =========================
  Future<void> loadAssignments() async {
    emit(DoctorLoading());

    try {
      final data = await repository.getAssignments();

      final pending = data.where((e) => e.status == "open").length;

      final active = data.where((e) => e.status == "closed").length;

      emit(DoctorLoaded(assignments: data, pending: pending, active: active));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  /// =========================
  /// CREATE ASSIGNMENT
  /// =========================
  Future<void> createAssignment({
    required String kind,
    required String title,
    required String description,
    required int totalMark,
    required DateTime dueDate,
    required String course, 

  List<File>? assignmentFiles, 
    File? modelAnswerFile,
  }) async {
    emit(DoctorUploading());

    try {
      await repository.createAssignment(
        kind: kind,
        title: title,
        description: description,
        totalMark: totalMark,
        dueDate: dueDate,
        course: course,
        assignmentFiles: assignmentFiles,  
        modelAnswerFile: modelAnswerFile,
      );

      await loadAssignments();

      emit(DoctorUploadSuccess());
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> getDoctorProfile() async {
    emit(DoctorLoading());

    try {
      final profile = await repository.getDoctorProfile();

      emit(DoctorProfileLoaded(profile));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> updateDoctorProfile({
    required String department,
    required List<String> courses,
  }) async {
    try {
      await repository.updateDoctorProfile(
        department: department,
        courses: courses,
      );

      // بدل ما تعملي loading تاني
      final profile = await repository.getDoctorProfile();

      emit(DoctorProfileLoaded(profile));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> getSubmissions(String assignmentId) async {
    emit(DoctorLoading());
    try {
      final submissions = await repository.getSubmissions(assignmentId);
      emit(DoctorSubmissionsLoaded(submissions));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> publishResults(String assignmentId) async {
    try {
      await repository.publishResults(assignmentId);
      emit(DoctorPublishSuccess());
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> getResultsRanking() async {
    emit(DoctorLoading());
    try {
      final results = await repository.getResultsRanking();
      emit(DoctorResultsLoaded(results));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> getResultsDetails(String assignmentId) async {
    emit(DoctorLoading());
    try {
      final details = await repository.getResultsDetails(assignmentId);
      emit(DoctorResultsDetailsLoaded(details));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }
  Future<void> uploadMaterial({
  required String course,
  required String title,
  List<File>? files,
  String? materialText,
}) async {
  try {
    await repository.uploadMaterial(
      course: course,
      title: title,
      files: files,
      materialText: materialText,
    );
    emit(DoctorMaterialUploadSuccess());
  } catch (e) {
    emit(DoctorError(e.toString()));
  }
}
Future<void> loadSubmissionReview(String submissionId) async {
  emit(DoctorLoading());
  try {
    final review = await repository.getSubmissionReview(submissionId);
    emit(DoctorReviewLoaded(review));
  } catch (e) {
    emit(DoctorError(e.toString()));
  }
}
}
