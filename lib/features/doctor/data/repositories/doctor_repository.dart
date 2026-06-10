import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:fairmark/features/doctor/data/models/doctor_model.dart';
import 'package:fairmark/features/doctor/data/models/submission_model.dart';
import 'package:fairmark/features/doctor/data/models/submission_review_model.dart';

class DoctorRepository {
  final Dio dio;

  DoctorRepository(this.dio);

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
    /// ========================
    /// STEP 1 — CREATE ASSIGNMENT
    /// ========================
    final formData = FormData();
    formData.fields.add(MapEntry("kind", kind));
    formData.fields.add(MapEntry("title", title));
    formData.fields.add(MapEntry("description", description));
    formData.fields.add(MapEntry("totalMark", totalMark.toString()));
    formData.fields.add(MapEntry("dueDate", dueDate.toIso8601String()));
    formData.fields.add(MapEntry("course", course));

    if (assignmentFiles != null && assignmentFiles.isNotEmpty) {
      for (final file in assignmentFiles) {
        formData.files.add(
          MapEntry(
            "assignmentFile",
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split('/').last,
            ),
          ),
        );
      }
    }

    if (modelAnswerFile != null) {
      formData.files.add(
        MapEntry(
          "modelAnswer",
          await MultipartFile.fromFile(
            modelAnswerFile.path,
            filename: modelAnswerFile.path.split('/').last,
          ),
        ),
      );
    }

    final createResponse = await dio.post(
      "/assignments",
      data: formData,
      options: Options(headers: {"Content-Type": "multipart/form-data"}),
    );

    print("CREATE RESPONSE: ${createResponse.data}");

    /// ========================
    /// STEP 2 — UPLOAD EXAM PAPER للـ VLM
    /// ========================
    if (assignmentFiles != null && assignmentFiles.isNotEmpty) {
      try {
        // جيبي الـ assignmentId من الـ response
        final assignmentId =
            createResponse.data['assignmentId'] ??
            createResponse.data['_id'] ??
            createResponse.data['id'];

        print("ASSIGNMENT ID FOR UPLOAD: $assignmentId");
        if (assignmentId != null) {
          final uploadFormData = FormData();

          for (final file in assignmentFiles) {
            uploadFormData.files.add(
              MapEntry(
                "files",
                await MultipartFile.fromFile(
                  file.path,
                  filename: file.path.split('/').last,
                ),
              ),
            );
          }

          final uploadResponse = await dio.post(
            "/assignments/$assignmentId/upload",
            data: uploadFormData,
            options: Options(headers: {"Content-Type": "multipart/form-data"}),
          );

          print("VLM UPLOAD RESPONSE: ${uploadResponse.data}");
        }
      } catch (e) {
        // مش هنوقف لو الـ upload فشل — الـ assignment اتعمل
        print("VLM UPLOAD ERROR (non-fatal): $e");
      }
    }
  }

  /// =========================
  /// GET ASSIGNMENTS
  /// =========================

  Future<List<AssignmentModel>> getAssignments() async {
    final response = await dio.get("/doctor/assignments");

    final responseData = response.data;

    List list;

    if (responseData is List) {
      list = responseData;
    } else if (responseData is Map && responseData["items"] != null) {
      list = responseData["items"];
    } else {
      throw Exception("Unknown response format: $responseData");
    }

    return list.map((e) => AssignmentModel.fromJson(e)).toList();
  }

  Future<DoctorProfileModel> getDoctorProfile() async {
    final response = await dio.get("/doctor/profile");
    print("DOCTOR PROFILE: ${response.data}");

    return DoctorProfileModel.fromJson(response.data);
  }

  Future<void> updateDoctorProfile({
    required String department,
    required List<String> courses,
  }) async {
    final response = await dio.put(
      "/doctor/profile",
      data: {"department": department, "courses": courses},
    );

    print(response.data);
  }

  Future<List<SubmissionModel>> getSubmissions(String assignmentId) async {
    final response = await dio.get(
      "/doctor/assignments/$assignmentId/submissions",
    );

    print("SUBMISSIONS RESPONSE: ${response.data}");

    final data = response.data;
    final List list = data['items'] ?? [];

    return list.map((e) => SubmissionModel.fromJson(e)).toList();
  }

  Future<void> publishResults(String assignmentId) async {
    await dio.patch(
      "/exams/$assignmentId/publish",
      data: {"published": true, "assignmentId": assignmentId},
    );
  }

  Future<List<AssignmentModel>> getResultsRanking() async {
    final response = await dio.get("/doctor/results/ranking");
    final list = response.data['items'] as List;
    return list.map((e) => AssignmentModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> getResultsDetails(String assignmentId) async {
    final response = await dio.get(
      "/doctor/results/$assignmentId/details",
      queryParameters: {"sortBy": "score"},
    );
    return response.data;
  }

  Future<void> uploadMaterial({
    required String course,
    required String title,
    String? description,
    String? materialText,
    List<File>? files,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry("course", course));
    formData.fields.add(MapEntry("title", title));
    if (description != null) {
      formData.fields.add(MapEntry("description", description));
    }
    if (materialText != null) {
      formData.fields.add(MapEntry("materialText", materialText));
    }
    if (files != null) {
      for (final file in files) {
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

    await dio.post(
      "/doctor/materials",
      data: formData,
      options: Options(headers: {"Content-Type": "multipart/form-data"}),
    );
  }

  Future<SubmissionReviewModel> getSubmissionReview(String submissionId) async {
    final response = await dio.get('/doctor/submissions/$submissionId/review');
    return SubmissionReviewModel.fromJson(response.data);
  }
}
