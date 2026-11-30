import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class PageLaporan extends StatelessWidget {
  const PageLaporan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Laporan', style: TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.primaryLight,
        elevation: 0,
      ),
      body: const Center(child: Text('Halaman Laporan')),
    );
  }
}