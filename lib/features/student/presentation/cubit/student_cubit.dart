import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fairmark/features/student/data/models/submission_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/assignment_model.dart';
import '../../data/models/student_model.dart';
import 'student_state.dart';

class StudentCubit extends Cubit<StudentState> {
  final Dio dio;

  StudentCubit(this.dio) : super(const StudentState());

  // ================= BOTTOM NAV =================
  int currentIndex = 0;

  void changeTab(int index) {
    currentIndex = index;
    emit(state.copyWith());
  }

  // ================= LOAD DASHBOARD =================
  Future<void> loadDashboard() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final assignmentsRes = await dio.get('/student/assignments');
      final examsRes = await dio.get('/student/exams');
      final dashboardRes = await dio.get('/student/dashboard');

      print("ASSIGNMENTS RESPONSE: ${assignmentsRes.data}");
      print("EXAMS RESPONSE: ${examsRes.data}");
      print("DASHBOARD RESPONSE: ${dashboardRes.data}");
      print("ASSIGNMENTS: ${assignmentsRes.data}");

      // Assignments
      final rawAssignments = assignmentsRes.data is List
          ? assignmentsRes.data
          : assignmentsRes.data['items'];

      final assignments = (rawAssignments as List)
          .map((e) => StudentAssignmentModel.fromJson(e))
          .toList();

      // Exams
      final rawExams = examsRes.data is List
          ? examsRes.data
          : examsRes.data['items'];

      final exams = (rawExams as List)
          .map((e) => StudentAssignmentModel.fromJson(e))
          .toList();

      emit(
        state.copyWith(
          isLoading: false,
          assignments: assignments,
          exams: exams,
          pendingAssignments:
              dashboardRes.data['summary']['pendingAssignments'] ?? 0,
          upcomingExams: dashboardRes.data['summary']['upcomingExams'] ?? 0,
        ),
      );
    } catch (e) {
      print("DASHBOARD ERROR: $e");

      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> submitAssignment({
    required String assignmentId,
    String? answerText,
    List<File>? answerFiles,
  }) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final formData = FormData();
      formData.fields.add(MapEntry("assignmentId", assignmentId));

      if (answerText != null && answerText.isNotEmpty) {
        formData.fields.add(MapEntry("answerText", answerText));
      }

      if (answerFiles != null && answerFiles.isNotEmpty) {
        for (final file in answerFiles) {
          formData.files.add(
            MapEntry(
              "files",
              await MultipartFile.fromFile(
                file.path,
                filename: file.path.split('/').last,
              ),
            ),
          );
        }
      }

      print("SUBMITTING: assignmentId=$assignmentId");
      print("FIELDS: ${formData.fields}");
      print("FILES COUNT: ${formData.files.length}");

      final response = await dio.post(
        '/submissions',
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );

      print("SUBMIT RESPONSE: ${response.data}");

      await loadDashboard();
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      print("SUBMIT ERROR: $e");
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  // ================= GET PROFILE =================
  Future<void> getStudentProfile() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final response = await dio.get('/student/profile');

      // final student = response.data['student'] ?? response.data;

      final profile = StudentProfileModel.fromJson(response.data);
      final passed = state.passedResults > 0
          ? state.passedResults
          : profile.passed;
      final failed = state.failedResults > 0
          ? state.failedResults
          : profile.failed;
      final total = state.totalResults > 0
          ? state.totalResults
          : profile.examsTaken;
          final updatedProfile = profile.copyWith(
      passed: passed,
      failed: failed,
      examsTaken: total,
    );

      emit(state.copyWith(isLoading: false, profile: updatedProfile));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  // ================= UPDATE PROFILE =================
  Future<void> updateStudentProfile({required List<String> courses}) async {
    try {
      await dio.put('/student/profile', data: {"courses": courses});

      await getStudentProfile(); // refresh بعد الـ update
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> loadResults() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final gradesRes = await dio.get('/grades/student');
      final assignmentsRes = await dio.get('/student/assignments');

      final rawGrades = gradesRes.data['grades'] as List? ?? [];
      final rawAssignments = assignmentsRes.data['items'] as List? ?? [];

      // map من assignmentId → assignment data
      final assignmentMap = {
        for (var a in rawAssignments) a['assignmentId'].toString(): a,
      };

      final graded = rawGrades.map((e) {
        final assignmentId = e['assignment_id']?.toString() ?? '';
        final assignmentData = assignmentMap[assignmentId];

        
        return StudentAssignmentModel(
          id: assignmentId,
          title: e['title'] ?? '',
          dueDate: assignmentData != null
              ? DateTime.parse(assignmentData['dueDate'])
              : DateTime.now(),
          totalMark: (e['total_mark'] ?? 0).toInt(),
          status: assignmentData?['status'] ?? 'ai_graded',
          action: 'view_submission',
          score: (e['score'] as num?)?.toInt(),
          similarity:
              (e['similarity'] as num?)?.toInt() ??
              (e['result']?['similarity'] as num?)?.toInt(),
          submissionId: e['submission_id']
              ?.toString(), // ← موجود في grades مباشرة
        );
      }).toList();

      final passed = graded
          .where((a) => (a.score ?? 0) >= (a.totalMark * 0.5))
          .length;
      final failed = graded.length - passed;

      emit(
        state.copyWith(
          isLoading: false,
          gradedAssignments: graded,
          totalResults: graded.length,
          passedResults: passed,
          failedResults: failed,
        ),
      );
    } catch (e) {
      print("RESULTS ERROR: $e");
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> loadSubmissionReview(String submissionId) async {
    try {
      emit(StudentLoading());

      final response = await dio.get(
        '/student/submissions/$submissionId/review',
      );

      print("REVIEW RAW RESPONSE: ${response.data}"); 

      // جرب الاتنين دول وشوف أيهم بيشتغل
      final data = response.data['data'] ?? response.data;
      final review = StudentSubmissionReviewModel.fromJson(data);

      print(
        "ITEMS COUNT: ${review.items.length}",
      ); // ← لو 0 يبقى مشكلة في الـ key

      emit(StudentReviewLoaded(review));
    } catch (e) {
      print("REVIEW ERROR: $e");
      emit(StudentError(e.toString()));
    }
  }
}

