import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // TAMBAHAN
import 'dart:convert'; // TAMBAHAN
import 'package:shared_preferences/shared_preferences.dart'; // TAMBAHAN
import '../utils/app_colors.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // --- TAMBAHAN CONTROLLER & STATE ---
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  bool _isLoading = false;
  int _userId = 1;

  @override
  void initState() {
    super.initState();
    _loadDataAwal(); // Ambil data dari memori HP saat halaman dibuka
  }

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // --- FUNGSI AMBIL DATA AWAL DARI MEMORI ---
  Future<void> _loadDataAwal() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getInt('user_id') ?? 1;
      _namaController.text = prefs.getString('user_nama') ?? '';
      _usernameController.text = prefs.getString('user_username') ?? '';
      // Bio diambil dari niche (bisa disesuaikan)
      _bioController.text = prefs.getString('user_bio') ?? ''; 
    });
  }

  // --- FUNGSI SIMPAN KE DATABASE ---
  Future<void> _saveProfile() async {
    if (_namaController.text.isEmpty || _usernameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan Username tidak boleh kosong!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://localhost/brandcollab-app/backend/update_profile.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": _userId,
          "nama_lengkap": _namaController.text,
          "username": _usernameController.text,
          "bio": _bioController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        // --- SIMPAN PERUBAHAN KE MEMORI HP ---
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_nama', _namaController.text);
        await prefs.setString('user_username', _usernameController.text);
        await prefs.setString('user_bio', _bioController.text);

        if (mounted) {
          Navigator.pop(context); // Kembali ke halaman profil
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: AppColors.mintGreen),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Profil', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Nama Lengkap'),
            // GUNAKAN CONTROLLER DI SINI
            _buildTextField('Nabila Putri', Icons.person_outline, controller: _namaController),
            const SizedBox(height: 20),
            _buildLabel('Username'),
            _buildTextField('@brandcollab', Icons.alternate_email, controller: _usernameController),
            const SizedBox(height: 20),
            _buildLabel('Bio / Deskripsi'),
            _buildTextField('Beauty & Lifestyle Creator', Icons.info_outline, maxLines: 3, controller: _bioController),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile, // PANGGIL FUNGSI SIMPAN
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
    );
  }

  // TAMBAHKAN PARAMETER CONTROLLER
  Widget _buildTextField(String hint, IconData icon, {int maxLines = 1, required TextEditingController controller}) {
    return TextField(
      controller: controller, // GUNAKAN CONTROLLER
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
      ),
    );
  }
}