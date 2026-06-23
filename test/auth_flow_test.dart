import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:syria/app/core/theme/app_theme.dart';
import 'package:syria/app/data/services/auth_service.dart';
import 'package:syria/app/modules/auth/controllers/auth_controller.dart';
import 'package:syria/app/modules/auth/views/login_view.dart';
import 'package:syria/app/modules/auth/views/signup_view.dart';
import 'package:syria/app/routes/app_routes.dart';

// ─────────────────────────── Mock service ────────────────────────────────────
// Implements IAuthService without touching Supabase at all.

class _MockAuthService implements IAuthService {
  @override
  Future<AuthResponse> signIn(String email, String password) =>
      Future.error(UnimplementedError('not called in widget tests'));

  @override
  Future<AuthResponse> signUp(String email, String password) =>
      Future.error(UnimplementedError('not called in widget tests'));

  @override
  Future<void> signOut() async {}

  @override
  User? get currentUser => null;
}

// ─────────────────────────── Test binding ────────────────────────────────────

class _TestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(authService: _MockAuthService()),
    );
  }
}

// ─────────────────────────── Helpers ─────────────────────────────────────────

Widget _buildApp({required String initialRoute}) => GetMaterialApp(
      textDirection: TextDirection.rtl,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      getPages: [
        GetPage(
          name: AppRoutes.LOGIN,
          page: () => const LoginView(),
          binding: _TestBinding(),
        ),
        GetPage(
          name: AppRoutes.SIGNUP,
          page: () => const SignupView(),
          binding: _TestBinding(),
        ),
        GetPage(
          name: AppRoutes.HOME,
          page: () => const Scaffold(body: Center(child: Text('Home'))),
        ),
      ],
    );

/// The Login screen has a 300px hero + form card + two buttons inside a
/// SingleChildScrollView.  The default test viewport (800×600) is too short
/// to see the buttons without scrolling.  Call this at the start of any test
/// that needs to tap a button on the Login screen.
void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

// ─────────────────────────────────────────────────────────────────────────────

void main() {
  setUp(Get.reset);
  tearDown(Get.reset);

  // ══════════════════════════ LOGIN SCREEN ══════════════════════════════════

  group('Login Screen —', () {
    testWidgets('1. renders hero title and tagline', (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      expect(find.text('اكتشف سوريا'), findsOneWidget);
      expect(find.text('تجربة لا تُنسى'), findsOneWidget);
    });

    testWidgets('2. renders exactly 2 form fields (email + password)',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('3. renders one ElevatedButton and one OutlinedButton',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('4. empty-email error when submitted with blank fields',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('الرجاء إدخال البريد الإلكتروني'), findsOneWidget);
    });

    testWidgets('5. invalid-email error for bad format', (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).at(0), 'notanemail');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('صيغة البريد الإلكتروني غير صحيحة'), findsOneWidget);
    });

    testWidgets('6. empty-password error when only email is valid',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('الرجاء إدخال كلمة المرور'), findsOneWidget);
    });

    testWidgets('7. password visibility toggle works', (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      // Starts hidden
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsNothing);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      // Now visible
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);

      // Toggle back to hidden
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('8. tapping signup button navigates to signup screen',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle();

      expect(find.text('إنشاء حساب'), findsOneWidget);
      expect(find.text('انضم إلينا واستكشف جمال سوريا'), findsOneWidget);
    });
  });

  // ══════════════════════════ SIGNUP SCREEN ════════════════════════════════

  group('Signup Screen —', () {
    testWidgets('9. renders exactly 3 form fields', (tester) async {
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.SIGNUP));
      await tester.pump();

      expect(find.byType(TextFormField), findsNWidgets(3));
    });

    testWidgets('10. empty-email error when submitted with blank fields',
        (tester) async {
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.SIGNUP));
      await tester.pump();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('الرجاء إدخال البريد الإلكتروني'), findsOneWidget);
    });

    testWidgets('11. short-password error (< 8 chars)', (tester) async {
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.SIGNUP));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
      await tester.enterText(find.byType(TextFormField).at(1), '1234567');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(
        find.text('كلمة المرور يجب أن تكون 8 أحرف على الأقل'),
        findsOneWidget,
      );
    });

    testWidgets('12. password-mismatch error', (tester) async {
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.SIGNUP));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.enterText(find.byType(TextFormField).at(2), 'different999');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
    });

    testWidgets('13. both password toggles work independently', (tester) async {
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.SIGNUP));
      await tester.pump();

      // Both hidden initially → 2 visibility_off icons
      expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
      expect(find.byIcon(Icons.visibility_outlined), findsNothing);

      // Toggle the password field (first icon)
      await tester.tap(find.byIcon(Icons.visibility_off_outlined).at(0));
      await tester.pump();

      // Password visible, confirm still hidden
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      // Toggle the confirm field
      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      // Both visible
      expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(2));
      expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);
    });

    testWidgets('14. back button navigates back to login screen',
        (tester) async {
      // Start from login so there is a back stack to pop
      _useTallViewport(tester);
      await tester.pumpWidget(_buildApp(initialRoute: AppRoutes.LOGIN));
      await tester.pump();

      // Navigate to signup
      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle();
      expect(find.text('إنشاء حساب'), findsOneWidget);

      // Tap the RTL back arrow
      await tester.tap(find.byIcon(Icons.arrow_forward_ios));
      await tester.pumpAndSettle();

      // Back to login
      expect(find.text('اكتشف سوريا'), findsOneWidget);
      expect(find.text('تجربة لا تُنسى'), findsOneWidget);
    });
  });
}
