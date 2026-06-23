class SurveyAnswer {
  final String userId;
  final List<String> interests;
  final List<String> goals;
  final DateTime createdAt;

  SurveyAnswer({
    required this.userId,
    required this.interests,
    required this.goals,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'interests': interests,
        'goals': goals,
        'created_at': createdAt.toIso8601String(),
      };
}
