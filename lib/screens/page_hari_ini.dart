import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'notifikasi_screen.dart'; 
import 'detail_kerja_sama.dart'; 
import '../models/kerja_sama_model.dart'; 
import 'add_deal_wizard.dart'; 
// BARIS import 'page_pembayaran.dart'; SUDAH DIHAPUS

class PageHariIni extends StatefulWidget {
  // TAMBAHAN: Menerima data nama dari halaman login
  final String namaUser;

  const PageHariIni({super.key, required this.namaUser});

  @override
  State<PageHariIni> createState() => _PageHariIniState();
}

class _PageHariIniState extends State<PageHariIni> {
  bool _isUploading = false;

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 19) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      _showSuccessMsg('Data berhasil diperbarui!');
    }
  }

  void _showSuccessMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.mintGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _handleUpload() async {
    setState(() => _isUploading = true);
    await Future.delayed(const Duration(seconds: 2)); 
    if (mounted) {
      setState(() => _isUploading = false);
      _showSuccessMsg('Berhasil! Draft video Glow Lab telah di-upload.');
    }
  }

  // --- FITUR BARU: DIALOG TAMBAH TASK ---
  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Tambah Task Baru', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          content: TextField(
            decoration: InputDecoration(
              hintText: 'Contoh: Rekam video...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary))
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showSuccessMsg('Task berhasil ditambahkan!');
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );
  }

  void _showAddMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              
              // FITUR: Membuka Wizard Tambah Kerja Sama
              _buildBottomSheetItem(Icons.handshake, 'Tambah Kerja Sama', () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AddDealWizard()));
              }),
              
              // FITUR: Membuka Dialog Tambah Task
              _buildBottomSheetItem(Icons.task_alt, 'Tambah Task', () {
                Navigator.pop(context);
                _showAddTaskDialog(); // Panggil dialog
              }),
              
              // FITUR: Membuka halaman Pembayaran
              _buildBottomSheetItem(Icons.payments, 'Metode pembayaran', () {
                Navigator.pop(context);
                // Navigasi ke halaman pembayaran (Index 3 di bottom nav)
                _showSuccessMsg('Silakan cek menu Pembayaran di navigasi bawah.');
              }),
              
              const Divider(),
              ListTile(
                title: const Center(
                  child: Text('Batal', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                ),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90.0),
        child: FloatingActionButton(
          onPressed: _showAddMenu,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 30),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(), 
            padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- PERUBAHAN: Menggunakan widget.namaUser ---
                        Text('${_getGreeting()}, ${widget.namaUser}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        Text('Semua collab aman, siap gas!', style: TextStyle(fontSize: 12, color: AppColors.textSecondary.withValues(alpha: 0.8))),
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _showSuccessMsg('Fitur Pencarian dibuka'),
                          child: _buildIconBtn(Icons.search)
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
                            );
                          },
                          child: _buildIconBtn(Icons.notifications_none, hasBadge: true)
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 24),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Upload draft video untuk Glow Lab', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const SizedBox(height: 6),
                      const Text('deadline hari ini, 18.00. Yuk selesaikan sekarang!', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _isUploading ? null : _handleUpload,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: _isUploading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Upload Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(child: _buildStatCard('6', 'Kerja Sama Aktif', Icons.folder)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('8', 'Deadline minggu ini', Icons.calendar_month)),
                  ],
                ),
                const SizedBox(height: 24),

                const Text('Perlu Perhatian', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                _buildInteractiveItem(Icons.error_outline, '3 deadline dalam 7 hari', Colors.orange, () => _showSuccessMsg('Membuka daftar deadline')),
                _buildInteractiveItem(Icons.edit_note, '2 revisi belum selesai', AppColors.primary, () => _showSuccessMsg('Membuka daftar revisi')),
                _buildInteractiveItem(Icons.inventory, 'Sample belum diterima: Kerja Sama', AppColors.textSecondary, () => _showSuccessMsg('Membuka detail sample')),
                
                const SizedBox(height: 24),

                const Text('Langkah Berikutnya', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () {
                      final dummyData = KerjaSama(
                        brandName: 'Glow Lab',
                        campaignName: 'Review serum Glow Lab',
                        platform: 'TikTok',
                        status: 'Berjalan',
                        progress: 0.4,
                        deadline: 'Sen, 4 Des',
                        paymentStatus: 'DP 50%',
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => DetailKerjaSama(data: dummyData)),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16), 
                        border: Border.all(color: AppColors.border)
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: AppColors.primary),
                          const SizedBox(width: 12),
                          const Expanded(child: Text('Glow Lab: Upload Draft Video', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                          Text('Lihat', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconBtn(IconData icon, {bool hasBadge = false}) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
        if (hasBadge)
          Positioned(
            right: 8, top: 8,
            child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
          )
      ],
    );
  }

  Widget _buildStatCard(String count, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: 12),
          Text(count, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildInteractiveItem(IconData icon, String text, Color iconColor, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        splashColor: AppColors.primaryLight,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
              const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}