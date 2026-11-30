import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- TAMBAHKAN IMPORT INI
import '../utils/app_colors.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'info_pembayaran_screen.dart';
import 'pengaturan_notifikasi_screen.dart';
import 'bantuan_screen.dart';

// --- UBAH DARI STATELESS MENJADI STATEFUL ---
class PageProfil extends StatefulWidget {
  final String namaUser;
  final String usernameUser;

  const PageProfil({
    super.key, 
    required this.namaUser, 
    required this.usernameUser
  });

  @override
  State<PageProfil> createState() => _PageProfilState();
}

class _PageProfilState extends State<PageProfil> {
  // State untuk menampung data yang akan ditampilkan
  String _namaTampil = '';
  String _usernameTampil = '';

  @override
  void initState() {
    super.initState();
    // Set pertama kali dari data yang dikirim login
    _namaTampil = widget.namaUser;
    _usernameTampil = widget.usernameUser;
    // Lalu coba ambil dari memori HP (jika ada update atau aplikasi baru dibuka)
    _loadDataDariMemori();
  }

  // Fungsi untuk mengambil data dari SharedPreferences
  Future<void> _loadDataDariMemori() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaTampil = prefs.getString('user_nama') ?? widget.namaUser;
      _usernameTampil = prefs.getString('user_username') ?? widget.usernameUser;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // --- AVATAR & NAMA ---
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: const Icon(Icons.person, size: 60, color: AppColors.primary),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // --- GUNAKAN VARIABEL DARI STATE ---
                  Text(_namaTampil, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  Text('@$_usernameTampil', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // --- MENU LIST (Sudah ada navigasinya) ---
            _buildMenuItem(
              context, 
              Icons.person_outline, 
              'Edit Profil', 
              const EditProfileScreen()
            ),
            _buildMenuItem(
              context, 
              Icons.account_balance_wallet_outlined, 
              'Info Pembayaran', 
              const InfoPembayaranScreen()
            ),
            _buildMenuItem(
              context, 
              Icons.notifications_none, 
              'Pengaturan Notifikasi', 
              const PengaturanNotifikasiScreen()
            ),
            _buildMenuItem(
              context, 
              Icons.help_outline, 
              'Bantuan & FAQ', 
              const BantuanScreen()
            ),
            
            const SizedBox(height: 30),
            const Divider(color: AppColors.border, thickness: 1),
            const SizedBox(height: 20),
            
            // --- TOMBOL LOGOUT ---
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  // Hapus memori login saat logout
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear(); 

                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.logout, color: Color(0xFFD9534F)),
                      SizedBox(width: 16),
                      Text('Logout', style: TextStyle(color: Color(0xFFD9534F), fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, Widget targetScreen) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen));
          },
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 24),
              const SizedBox(width: 16),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary, fontWeight: FontWeight.w500))),
              const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}