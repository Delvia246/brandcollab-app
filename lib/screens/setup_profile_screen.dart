import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'main_navigation.dart';

class SetupProfileScreen extends StatefulWidget {
  const SetupProfileScreen({super.key});

  @override
  State<SetupProfileScreen> createState() => _SetupProfileScreenState();
}

class _SetupProfileScreenState extends State<SetupProfileScreen> {
  bool _isLoading = false;

  // --- CONTROLLER UNTUK MEMANTAU KETIKAN ---
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _waController = TextEditingController();
  final TextEditingController _rekeningController = TextEditingController();
  final TextEditingController _pemilikController = TextEditingController();

  // State untuk Chip Pilihan
  final List<String> _platforms = ['Tiktok', 'Instagram', 'Youtube', 'Shopee', 'Snack Video', 'Lainnya'];
  final List<String> _selectedPlatforms = []; // Kosong di awal

  final List<String> _niches = ['Beauty', 'Fashion', 'Food', 'Tech', 'Parenting', 'Travel', 'Lainnya'];
  final List<String> _selectedNiches = []; // Kosong di awal

  final List<String> _banks = ['BCA', 'BRI', 'Mandiri', 'ShopeePay', 'Lainnya'];
  String _selectedBank = 'BCA';

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_updateProgress);
    _usernameController.addListener(_updateProgress);
    _emailController.addListener(_updateProgress);
    _waController.addListener(_updateProgress);
    _rekeningController.addListener(_updateProgress);
    _pemilikController.addListener(_updateProgress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _waController.dispose();
    _rekeningController.dispose();
    _pemilikController.dispose();
    super.dispose();
  }

  void _updateProgress() {
    setState(() {}); 
  }

  double get _progressPercentage {
    int totalFields = 9; 
    int filledFields = 0;

    if (_nameController.text.isNotEmpty) filledFields++;
    if (_usernameController.text.isNotEmpty) filledFields++;
    if (_selectedPlatforms.isNotEmpty) filledFields++; 
    if (_selectedNiches.isNotEmpty) filledFields++; 
    if (_emailController.text.isNotEmpty) filledFields++;
    if (_waController.text.isNotEmpty) filledFields++;
    if (_selectedBank.isNotEmpty) filledFields++; 
    if (_rekeningController.text.isNotEmpty) filledFields++;
    if (_pemilikController.text.isNotEmpty) filledFields++;

    return filledFields / totalFields;
  }

  void _handleSave() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    
    if (mounted) {
      setState(() => _isLoading = false);
      
      // --- PERUBAHAN: Ambil data dari input user ---
      // Jika user mengetik nama, pakai nama itu. Jika kosong, pakai 'Kreator Baru'.
      String finalName = _nameController.text.isNotEmpty ? _nameController.text : 'Kreator Baru';
      String finalUsername = _usernameController.text.isNotEmpty ? _usernameController.text : 'kreator';

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => MainNavigation(
            namaUser: finalName, 
            usernameUser: finalUsername,
          )
        ),
        (route) => false, 
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final int percent = (_progressPercentage * 100).toInt();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Complete Profile',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Setup Progress', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text('$percent% Completed', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _progressPercentage, 
                backgroundColor: AppColors.primaryLight,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 30),

            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 3),
                    ),
                    child: const Icon(Icons.person, size: 60, color: AppColors.primary),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _buildSectionTitle('Informasi Dasar'),
            const SizedBox(height: 16),

            _buildLabel('Nama Lengkap'),
            _buildTextField('Contoh: Nabila Putri', _nameController),
            const SizedBox(height: 16),

            _buildLabel('User Name'),
            _buildTextField('@brandcollab', _usernameController),
            const SizedBox(height: 16),

            _buildLabel('Platform Utama'),
            _buildChips(_platforms, _selectedPlatforms, isMultiSelect: true),
            const SizedBox(height: 16),

            _buildLabel('Niche Konten'),
            _buildChips(_niches, _selectedNiches, isMultiSelect: true),
            const SizedBox(height: 24),

            const Divider(),
            const SizedBox(height: 16),

            _buildSectionTitle('Kontak'),
            const SizedBox(height: 16),

            _buildLabel('Email Kontak'),
            _buildTextField('namakamu@gmail.com', _emailController, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 16),

            _buildLabel('Nomor WhatsApp'),
            _buildTextField('+62 812 3456 7890', _waController, keyboardType: TextInputType.phone),
            const SizedBox(height: 24),

            const Divider(),
            const SizedBox(height: 16),

            _buildSectionTitle('Info Pembayaran'),
            const SizedBox(height: 16),

            _buildLabel('Bank / E-Wallet'),
            _buildChips(_banks, [_selectedBank], isMultiSelect: false), 
            const SizedBox(height: 16),

            _buildLabel('Nomor Rekening'),
            _buildTextField('Contoh: 1234567890', _rekeningController, keyboardType: TextInputType.number),
            const SizedBox(height: 16),

            _buildLabel('Nama Pemilik Rekening'),
            _buildTextField('Sesuai buku tabungan / akun', _pemilikController),
            
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: AppColors.primary.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : const Text(
                        'Simpan dan Lanjutkan', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0)
                      ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
      ),
    );
  }

  Widget _buildChips(List<String> options, List<String> selectedList, {required bool isMultiSelect}) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((option) {
        final isSelected = selectedList.contains(option);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isMultiSelect) {
                if (isSelected) {
                  selectedList.remove(option);
                } else {
                  selectedList.add(option);
                }
              } else {
                selectedList.clear();
                selectedList.add(option);
                _selectedBank = option;
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  const Icon(Icons.check, size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Text(
                  option,
                  style: TextStyle(
                    fontSize: 13,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}