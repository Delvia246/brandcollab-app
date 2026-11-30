import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isVisible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFD19CA9),
              AppColors.primary,
              Color(0xFFB57C8E),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Teks "BC." di pojok kiri atas
              const Positioned(
                top: 20,
                left: 24,
                child: Text(
                  'BC.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                  ),
                ),
              ),

              // KONTEN TENGAH
              Center(
                child: AnimatedOpacity(
                  duration: const Duration(seconds: 1),
                  opacity: _isVisible ? 1.0 : 0.0,
                  child: AnimatedSlide(
                    duration: const Duration(seconds: 1),
                    offset: _isVisible ? Offset.zero : const Offset(0, 0.1),
                    curve: Curves.easeOutCubic,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // --- LOGO DIBESARKAN ---
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15), // Shadow lebih tegas
                                blurRadius: 50,
                                spreadRadius: 10,
                              )
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/logo_brandcollab.png',
                            // UKURAN DIPERBESAR JADI 75% LEBAR LAYAR
                            width: size.width > 450 ? 350 : size.width * 0.75, 
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported, size: 150, color: Colors.white54);
                            },
                          ),
                        ),
                        
                        const SizedBox(height: 50), // Jarak diperlebar sedikit
                        
                        // Teks BrandCollab
                        const Text(
                          'BrandCollab',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 38, // Teks juga sedikit diperbesar
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Tagline
                        const Text(
                          'From brief to paid',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // TOMBOL DI PALING BAWAH
              Positioned(
                bottom: 40,
                left: 24,
                right: 24,
                child: AnimatedOpacity(
                  duration: const Duration(seconds: 1),
                  opacity: _isVisible ? 1.0 : 0.0,
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        elevation: 10,
                        shadowColor: Colors.black.withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}