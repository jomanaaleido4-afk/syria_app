import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/survey_model.dart';
import '../../services/supabase_service.dart';
import '../routes/app_routes.dart';

class OnboardingSurveyController extends GetxController {
  final SupabaseService _supabaseService;

  OnboardingSurveyController({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  final RxList<String> selectedInterests = <String>[].obs;
  final RxList<String> selectedGoals = <String>[].obs;
  final RxBool isLoading = false.obs;

  void toggleInterest(String value) {
    if (selectedInterests.contains(value)) {
      selectedInterests.remove(value);
    } else {
      selectedInterests.add(value);
    }
  }

  void toggleGoal(String value) {
    if (selectedGoals.contains(value)) {
      selectedGoals.remove(value);
    } else {
      selectedGoals.add(value);
    }
  }

  Future<void> submitSurvey() async {
    if (selectedInterests.isEmpty) {
      Get.snackbar(
        'تنبيه',
        'اختر اهتماماً واحداً على الأقل',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (selectedGoals.isEmpty) {
      Get.snackbar(
        'تنبيه',
        'اختر هدفاً واحداً على الأقل',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading(true);
    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;
      final answer = SurveyAnswer(
        userId: userId,
        interests: selectedInterests.toList(),
        goals: selectedGoals.toList(),
        createdAt: DateTime.now(),
      );
      await _supabaseService.saveSurveyAnswers(answer);
      Get.offAllNamed(AppRoutes.HOME);
    } catch (_) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء حفظ بياناتك، حاول مرة أخرى',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading(false);
    }
  }
}
