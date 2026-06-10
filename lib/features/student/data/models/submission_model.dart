
class StudentSubmissionReviewModel {
  final String submissionId;
  final String assignmentId;
  final String title;
  final String course;
  final double score;
  final List<ReviewItem> items;

  StudentSubmissionReviewModel({
    required this.submissionId,
    required this.assignmentId,
    required this.title,
    required this.course,
    required this.score,
    required this.items,
  });

  factory StudentSubmissionReviewModel.fromJson(Map<String, dynamic> json) {
    return StudentSubmissionReviewModel(
      submissionId: json['submissionId'] ?? '',
      assignmentId: json['assignmentId'] ?? '',
      title: json['title'] ?? '',
      course: json['course'] ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0,
      items: (json['items'] as List? ?? [])
          .map((e) => ReviewItem.fromJson(e))
          .toList(),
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
