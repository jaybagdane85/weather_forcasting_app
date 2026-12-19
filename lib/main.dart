import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';

const supabaseUrl = 'https://nkiajmffrobkixxnmiml.supabase.co';
const supabaseAnonKey = 'sb_publishable_fHy0n0SNEAfiUv9OkznlRg_Tt6hiDt3';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );
  Get.put<SupabaseClient>(Supabase.instance.client, permanent: true);
  runApp(const SkyCastApp());
}

class SkyCastApp extends StatelessWidget {
  const SkyCastApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'SkyCast',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    initialBinding: InitialBinding(),
    initialRoute: AppRoutes.home,
    getPages: AppPages.pages,
  );
}
