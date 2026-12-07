import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Tambahan untuk mendeteksi Web vs HP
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
      // --- BAGIAN UTAMA UNTUK MENGATUR LAYAR ---
      builder: (context, child) {
        // Jika dibuka di Web/Laptop
        if (kIsWeb) {
          final screenSize = MediaQuery.of(context).size;
          
          // Tentukan tinggi frame. Kalau layar laptop pendek, sesuaikan otomatis.
          double frameHeight = 850; 
          if (screenSize.height < 900) {
            frameHeight = screenSize.height * 0.9; // Ambil 90% dari tinggi layar
          }

          return Container(
            color: const Color(0xFFE5E5EA), // Warna background abu-abu khas web
            alignment: Alignment.center,
            child: Container(
              width: 400, // Ukuran lebar khas iPhone
              height: frameHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(45), // Sudut membulat ala iPhone
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 30,
                    spreadRadius: 5,
                    offset: const Offset(0, 10), // Bayangan ke bawah
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45), // Potong isi aplikasi agar ikut membulat
                child: MediaQuery(
                  // Memaksa aplikasi menganggap layarnya selebar HP, bukan laptop
                  data: MediaQuery.of(context).copyWith(
                    size: Size(400, frameHeight), 
                    padding: EdgeInsets.zero, // Hilangkan notch/bengkokan bawaan web
                  ),
                  child: child!,
                ),
              ),
            ),
          );
        }
        
        // Jika dibuka di HP asli (Android/iOS), tampilkan normal full screen
        return child!;
      },
      home: const SplashScreen(),
    );
  }
}