import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // TAMBAHAN: Untuk API
import 'dart:convert'; // TAMBAHAN: Untuk JSON
import 'package:shared_preferences/shared_preferences.dart'; 
import '../utils/app_colors.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'info_pembayaran_screen.dart';
import 'pengaturan_notifikasi_screen.dart';
import 'bantuan_screen.dart';

class PageProfil extends StatefulWidget {
  final String? namaUser;
  final String? usernameUser;

  const PageProfil({
    super.key, 
    this.namaUser, 
    this.usernameUser 
  });

  @override
  State<PageProfil> createState() => _PageProfilState();
}

class _PageProfilState extends State<PageProfil> {
  String _namaTampil = '';
  String _usernameTampil = '';

  // --- STATE BARU UNTUK DATA DINAMIS ---
  bool _isLoading = true;
  String _emailTampil = '-';
  String _roleTampil = 'Kreator';
  int _totalSelesai = 0;
  String _ratingTampil = '0.0';
  int _totalUlasan = 0;
  List<dynamic> _listUlasan = [];

  @override
  void initState() {
    super.initState();
    _namaTampil = widget.namaUser ?? 'User'; 
    _usernameTampil = widget.usernameUser ?? 'user';
    
    // Panggil fungsi ambil data profil
    _fetchProfileData();
  }

  // --- FUNGSI BARU: AMBIL DATA DARI DATABASE ---
  Future<void> _fetchProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    int userId = prefs.getInt('user_id') ?? 1;

    // Ambil data dasar dari memori dulu agar UI tidak kosong saat loading
    _namaTampil = prefs.getString('user_nama') ?? widget.namaUser ?? 'User';
    _usernameTampil = prefs.getString('user_username') ?? widget.usernameUser ?? 'user';

    try {
      final response = await http.get(
        Uri.parse('http://localhost/brandcollab-app/backend/get_profile.php?user_id=$userId')
      );
      
      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        if (mounted) {
          setState(() {
            _namaTampil = data['data']['nama'] ?? _namaTampil;
            _emailTampil = data['data']['email'] ?? '-';
            _roleTampil = data['data']['role'] ?? 'Kreator';
            _totalSelesai = int.tryParse(data['data']['total_selesai'].toString()) ?? 0;
            _ratingTampil = data['data']['rating'].toString();
            _totalUlasan = int.tryParse(data['data']['total_ulasan'].toString()) ?? 0;
            _listUlasan = data['data']['reviews'] ?? [];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetch profil: $e");
      if (mounted) setState(() => _isLoading = false);
    }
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
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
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
                      Text(_namaTampil, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      Text('@$_usernameTampil', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      // Badge Role
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _roleTampil, 
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // --- TAMBAHAN BARU: KARTU STATISTIK & RATING ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text('$_totalSelesai', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          const SizedBox(height: 4),
                          const Text('Kerja Sama\nSelesai', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                      Container(width: 1, height: 40, color: AppColors.border),
                      Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 24),
                              const SizedBox(width: 4),
                              Text(_ratingTampil, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('dari $_totalUlasan Ulasan', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // --- TAMBAHAN BARU: DAFTAR ULASAN TERBARU ---
                if (_listUlasan.isNotEmpty) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Ulasan Terbaru', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  ),
                  const SizedBox(height: 12),
                  ..._listUlasan.map((review) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(review['reviewer_name'] ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Row(
                                children: List.generate(5, (index) {
                                  int rating = int.tryParse(review['rating'].toString()) ?? 0;
                                  return Icon(
                                    index < rating ? Icons.star : Icons.star_border,
                                    color: Colors.amber, size: 14,
                                  );
                                }),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            review['comment'] ?? 'Tidak ada komentar.', 
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                ],
                // ------------------------------------------------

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
                
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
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