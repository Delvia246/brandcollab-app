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
        useMaterial3: true, 
      ),
      // Builder ini berfungsi membatasi lebar layar saat dibuka di Web/Chrome
      builder: (context, child) {
        return Container(
          color: AppColors.background, // Memberi warna pada pinggiran layar web (kiri-kanan)
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: child!, // <--- PERBAIKAN: Tambahkan tanda seru (!) di sini
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}