import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_routes.dart';
import '../../../../services/supabase_service.dart';

class AuthController extends GetxController {
  final IAuthService _authService;

  // Optional injection — production uses AuthService(), tests inject a mock
  AuthController({IAuthService? authService})
      : _authService = authService ?? AuthService();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;

  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();

  void togglePasswordVisibility() => isPasswordHidden.toggle();
  void toggleConfirmPasswordVisibility() => isConfirmPasswordHidden.toggle();

  // Called before navigating Login → Signup to prevent state leakage
  void clearForNavigation() {
    passwordController.clear();
    confirmPasswordController.clear();
    isPasswordHidden.value = true;
    isConfirmPasswordHidden.value = true;
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    isLoading(true);
    try {
      final response = await _authService.signIn(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      if (response.user != null) {
        // Instantiated locally so tests (which fail before reaching this branch)
        // never touch Supabase.instance.client.
        bool hasCompleted = false;
        try {
          hasCompleted = await SupabaseService()
              .hasSurveyCompleted(response.user!.id);
        } catch (_) {
          // Network error — default to showing the survey
        }
        Get.offAllNamed(
          hasCompleted ? AppRoutes.HOME : AppRoutes.ONBOARDING_SURVEY,
        );
      }
    } on AuthException catch (e) {
      Get.snackbar(
        'خطأ',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading(false);
    }
  }

  Future<void> signUp() async {
    if (!signupFormKey.currentState!.validate()) return;
    if (passwordController.text != confirmPasswordController.text) {
      Get.snackbar(
        'خطأ',
        'كلمتا المرور غير متطابقتين',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    isLoading(true);
    try {
      final response = await _authService.signUp(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      if (response.user != null) {
        // New users always see the onboarding survey first
        Get.offAllNamed(AppRoutes.ONBOARDING_SURVEY);
      }
    } on AuthException catch (e) {
      Get.snackbar(
        'خطأ',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading(false);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
