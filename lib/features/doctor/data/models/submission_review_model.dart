// submission_review_model.dart

class SubmissionReviewModel {
  final String submissionId;
  final String assignmentId;
  final String assignmentTitle;
  final String course;
  final ReviewStudent student;
  final double score;
  final String status;
  final List<ReviewItem> items;

  SubmissionReviewModel({
    required this.submissionId,
    required this.assignmentId,
    required this.assignmentTitle,
    required this.course,
    required this.student,
    required this.score,
    required this.status,
    required this.items,
  });

  factory SubmissionReviewModel.fromJson(Map<String, dynamic> json) {
    return SubmissionReviewModel(
      submissionId: json['submissionId'] ?? '',
      assignmentId: json['assignmentId'] ?? '',
      assignmentTitle: json['assignmentTitle'] ?? '',
      course: json['course'] ?? '',
      student: ReviewStudent.fromJson(json['student'] ?? {}),
      score: (json['score'] as num?)?.toDouble() ?? 0,
      status: json['status'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((e) => ReviewItem.fromJson(e))
          .toList(),
    );
  }
}

class ReviewStudent {
  final String id;
  final String name;
  final String email;

  ReviewStudent({required this.id, required this.name, required this.email});

  factory ReviewStudent.fromJson(Map<String, dynamic> json) {
    return ReviewStudent(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class ReviewItem {
  final int questionId;
  final String question;
  final String studentAnswer;
  final String correctAnswer;
  final String answerStatus;
  final double score;
  final double maxScore;
  final String feedback;
  final String gradingMode;
  final bool needsManualReview;
  final bool isCorrect;
  final String resultStatus;
  final double? similarity;
  final AiDetection? aiDetection;

  ReviewItem({
    required this.questionId,
    required this.question,
    required this.studentAnswer,
    required this.correctAnswer,
    required this.answerStatus,
    required this.score,
    required this.maxScore,
    required this.feedback,
    required this.gradingMode,
    required this.needsManualReview,
    required this.isCorrect,
    required this.resultStatus,
    this.similarity,
    this.aiDetection,
  });

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      questionId: json['questionId'] ?? 0,
      question: json['question'] ?? '',
      studentAnswer: json['studentAnswer'] ?? '',
      correctAnswer: json['correctAnswer'] ?? '',
      answerStatus: json['answerStatus'] ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0,
      maxScore: (json['maxScore'] as num?)?.toDouble() ?? 1,
      feedback: json['feedback'] ?? '',
      gradingMode: json['gradingMode'] ?? '',
      needsManualReview: json['needsManualReview'] ?? false,
      isCorrect: json['isCorrect'] ?? false,
      resultStatus: json['resultStatus'] ?? '',
      similarity: (json['similarity'] as num?)?.toDouble(),
      aiDetection: json['aiDetection'] != null
          ? AiDetection.fromJson(json['aiDetection'])
          : null,
    );
  }
}

class AiDetection {
  final double aiPercentage;
  final double humanPercentage;
  final String decision;

  AiDetection({
    required this.aiPercentage,
    required this.humanPercentage,
    required this.decision,
  });

  factory AiDetection.fromJson(Map<String, dynamic> json) {
    return AiDetection(
      aiPercentage: (json['ai_percentage'] as num?)?.toDouble() ?? 0,
      humanPercentage: (json['human_percentage'] as num?)?.toDouble() ?? 100,
      decision: json['decision'] ?? 'accepted',
    );
  }
}
