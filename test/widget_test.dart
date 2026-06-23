// Smoke test: app boots to the login screen without crashing.
// Full auth-flow tests live in test/auth_flow_test.dart.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:syria/app/core/theme/app_theme.dart';
import 'package:syria/app/data/services/auth_service.dart';
import 'package:syria/app/modules/auth/controllers/auth_controller.dart';
import 'package:syria/app/modules/auth/views/login_view.dart';
import 'package:syria/app/routes/app_routes.dart';

class _MockAuthService implements IAuthService {
  @override
  Future<AuthResponse> signIn(String e, String p) =>
      Future.error(UnimplementedError());
  @override
  Future<AuthResponse> signUp(String e, String p) =>
      Future.error(UnimplementedError());
  @override
  Future<void> signOut() async {}
  @override
  User? get currentUser => null;
}

class _TestBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut<AuthController>(
        () => AuthController(authService: _MockAuthService()),
      );
}

void main() {
  setUp(Get.reset);
  tearDown(Get.reset);

  testWidgets('app boots to login screen without crashing', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      textDirection: TextDirection.rtl,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.LOGIN,
      getPages: [
        GetPage(
          name: AppRoutes.LOGIN,
          page: () => const LoginView(),
          binding: _TestBinding(),
        ),
      ],
    ));
    await tester.pump();

    expect(find.text('اكتشف سوريا'), findsOneWidget);
  });
}
