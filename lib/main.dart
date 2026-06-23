import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/core/theme/app_theme.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

  void main() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Supabase.initialize(
      url: 'https://huthedsvbmssrgiqlxdx.supabase.co',
      publishableKey: "sb_publishable_bq0tbgqWBO5YyjshNDKoLQ_KpPg9WIw",
    );
   runApp(const MyApp());
  }

final supabase = Supabase.instance.client;
class MyApp extends StatelessWidget {
   const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'اكتشف سوريا',
      debugShowCheckedModeBanner: false,
      textDirection: TextDirection.rtl,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.LOGIN,
      getPages: AppPages.routes,
    );
  }
}
