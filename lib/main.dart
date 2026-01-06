import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'controllers/auth_controller.dart';
import 'views/dashboard_view.dart';
import 'views/auth/login_view.dart';
import 'bindings/initial_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.put(ThemeController());
    final authController = Get.put(AuthController());

    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Tailor Customer Management',
        initialBinding: InitialBinding(),
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.isDark.value ? ThemeMode.dark : ThemeMode.light,
        home: _getInitialRoute(authController),
        defaultTransition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 400),
        getPages: [
          GetPage(
            name: '/',
            page: () => const DashboardView(),
            transition: Transition.fadeIn,
            transitionDuration: const Duration(milliseconds: 400),
          ),
          GetPage(
            name: '/login',
            page: () => const LoginView(),
            transition: Transition.fadeIn,
            transitionDuration: const Duration(milliseconds: 400),
          ),
        ],
      ),
    );
  }

  Widget _getInitialRoute(AuthController authController) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          return const DashboardView();
        }
        return const LoginView();
      },
    );
  }
}
