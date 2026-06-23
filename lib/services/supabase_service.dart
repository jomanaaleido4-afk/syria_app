import 'package:supabase_flutter/supabase_flutter.dart';
import '../app/models/survey_model.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  Future<void> saveSurveyAnswers(SurveyAnswer answer) async {
    await _client.from('survey_answers').insert(answer.toJson());
  }

  /// Returns true if the user has already submitted the onboarding survey.
  Future<bool> hasSurveyCompleted(String userId) async {
    final result = await _client
        .from('survey_answers')
        .select('user_id')
        .eq('user_id', userId)
        .limit(1);
    return result.isNotEmpty;
  }
}
