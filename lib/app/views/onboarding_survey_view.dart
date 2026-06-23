import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/onboarding_survey_controller.dart';
import '../core/constants/app_colors.dart';

class OnboardingSurveyView extends StatelessWidget {
  const OnboardingSurveyView({super.key});

  static const _interests = [
    'آثار وتاريخ',
    'طبيعة وجبال',
    'ثقافة وفنون',
    'مطبخ وأطعمة',
    'مغامرة وتسلق',
    'تصوير وسياحة',
  ];

  static const _goals = [
    'رحلة عائلية',
    'رحلة رومانسية',
    'استكشاف وتعلم',
    'راحة واسترخاء',
    'تغطية ومحتوى',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OnboardingSurveyController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 36),
              _buildQuestion(
                label: 'ما هي اهتماماتك؟',
                options: _interests,
                selected: controller.selectedInterests,
                onTap: controller.toggleInterest,
              ),
              const SizedBox(height: 32),
              _buildQuestion(
                label: 'ما الذي تبحث عنه في رحلتك؟',
                options: _goals,
                selected: controller.selectedGoals,
                onTap: controller.toggleGoal,
              ),
              const SizedBox(height: 44),
              Obx(() => _buildSubmitButton(controller)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.explore_outlined,
            color: AppColors.gold,
            size: 28,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'أخبرنا عن نفسك',
          style: GoogleFonts.cairo(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'سنساعدك في اكتشاف أجمل الأماكن في سوريا',
          style: GoogleFonts.cairo(
            fontSize: 14,
            color: AppColors.textHint,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestion({
    required String label,
    required List<String> options,
    required RxList<String> selected,
    required void Function(String) onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Obx(
          () => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: options.map((option) {
              final isSelected = selected.contains(option);
              return GestureDetector(
                onTap: () => onTap(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.inputBorder,
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    option,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(OnboardingSurveyController controller) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed:
            controller.isLoading.value ? null : controller.submitSurvey,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.65),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: controller.isLoading.value
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                'ابدأ الرحلة',
                style: GoogleFonts.cairo(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
