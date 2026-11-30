import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(const BrandCollabApp());
}

class BrandCollabApp extends StatelessWidget {
  const BrandCollabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrandCollab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true, // Menggunakan Material 3 standar Flutter terbaru
      ),
      // Builder ini berfungsi membatasi lebar layar saat dibuka di Web/Chrome
      builder: (context, child) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: child,
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}