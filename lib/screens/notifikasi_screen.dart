import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Notifikasi', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Tandai semua dibaca', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildNotifItem(
            icon: Icons.check_circle, 
            iconColor: AppColors.mintGreen,
            title: 'Glow Lab revisi kecil', 
            desc: 'Hook diubah jadi 3 detik, tolong dicek ya.', 
            time: '2 jam lalu', 
            isUnread: true
          ),
          _buildNotifItem(
            icon: Icons.access_time_filled, 
            iconColor: AppColors.primary,
            title: 'Deadline Glow Lab 18.00', 
            desc: 'Draft video harus diupload sebelum jam 6 sore.', 
            time: '5 jam lalu', 
            isUnread: true
          ),
          _buildNotifItem(
            icon: Icons.campaign, 
            iconColor: AppColors.softYellow,
            title: 'Jadwal Posting Raja Sepatu 1 hari lagi', 
            desc: 'Jangan lupa siapkan caption dan link affiliate.', 
            time: '1 hari lalu', 
            isUnread: false
          ),
          _buildNotifItem(
            icon: Icons.inventory, 
            iconColor: AppColors.mintGreen,
            title: 'Sample Nike Sport sudah dikirim', 
            desc: 'Cek nomor resi di detail kerja sama.', 
            time: '2 hari lalu', 
            isUnread: false
          ),
        ],
      ),
    );
  }

  Widget _buildNotifItem({required IconData icon, required Color iconColor, required String title, required String desc, required String time, required bool isUnread}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ikon Kiri
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          
          // Teks Tengah
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary))),
                    Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
              ],
            ),
          ),
          
          // Titik Biru Jika Belum Dibaca
          if (isUnread) ...[
            const SizedBox(width: 8),
            Container(
              width: 8, height: 8,
              decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            )
          ]
        ],
      ),
    );
  }
}