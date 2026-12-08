import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; 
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
      builder: (context, child) {
        if (kIsWeb) {
          final screenSize = MediaQuery.of(context).size;
          double frameHeight = 850; 
          if (screenSize.height < 900) {
            frameHeight = screenSize.height * 0.9; 
          }

          return Container(
            color: const Color(0xFFE5E5EA), 
            alignment: Alignment.center,
            child: Container(
              width: 400, 
              height: frameHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(45), 
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15), // <-- SUDAH DIPERBAIKI
                    blurRadius: 30,
                    spreadRadius: 5,
                    offset: const Offset(0, 10), 
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45), 
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: Size(400, frameHeight), 
                    padding: EdgeInsets.zero, 
                  ),
                  child: child!,
                ),
              ),
            ),
          );
        }
        return child!;
      },
      home: const SplashScreen(),
    );
  }
}