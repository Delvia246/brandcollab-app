import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // <-- TAMBAHKAN INI
import 'dart:convert'; // <-- TAMBAHKAN INI
import '../utils/app_colors.dart';

class AddDealWizard extends StatefulWidget {
  const AddDealWizard({super.key});

  @override
  State<AddDealWizard> createState() => _AddDealWizardState();
}

class _AddDealWizardState extends State<AddDealWizard> {
  int _currentStep = 0;
  bool _isSaving = false; // <-- TAMBAHKAN INI untuk indikator loading

  // Controllers untuk menyimpan data sementara
  final _brandController = TextEditingController();
  final _campaignController = TextEditingController();
  final _feeController = TextEditingController();
  
  // <-- TAMBAHKAN CONTROLLER BARU INI agar teksnya bisa dibaca -->
  final _briefLinkController = TextEditingController();
  final _datePostingController = TextEditingController();
  final _paymentTermController = TextEditingController();

  @override
  void dispose() {
    _brandController.dispose();
    _campaignController.dispose();
    _feeController.dispose();
    _briefLinkController.dispose();
    _datePostingController.dispose();
    _paymentTermController.dispose();
    super.dispose();
  }

  // <-- UBAH FUNGSI INI MENJADI ASYNC -->
  Future<void> _nextStep() async {
    if (_currentStep < 5) {
      setState(() => _currentStep++);
    } else {
      // Jika di step terakhir, panggil fungsi simpan ke database
      await _simpanKeDatabase();
    }
  }

  // <-- FUNGSI BARU UNTUK SIMPAN KE DATABASE -->
  Future<void> _simpanKeDatabase() async {
    // 1. Validasi input minimal
    if (_brandController.text.isEmpty || _campaignController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama Brand dan Campaign wajib diisi!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // 2. Tembak API PHP
      final response = await http.post(
        // Pastikan URL ini sesuai dengan folder backend-mu
        Uri.parse('http://localhost/brandcollab-app/backend/add_deal.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "brand_name": _brandController.text,
          "campaign_name": _campaignController.text,
          "platform": "TikTok", // Default sementara
          // Jika fee kosong, isi Rp 0
          "payment_amount": _feeController.text.isNotEmpty ? "Rp ${_feeController.text}" : "Rp 0",
          // Jika deadline kosong, isi Tanpa Deadline
          "deadline": _datePostingController.text.isNotEmpty ? _datePostingController.text : "Tanpa Deadline",
        }),
      );

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        if (mounted) {
          // 3. Jika sukses, kembali ke halaman sebelumnya dan kirim nilai 'true'
          Navigator.pop(context, true); 
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kerja Sama Berhasil Ditambahkan!'), backgroundColor: AppColors.mintGreen),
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _cancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Kerja Sama Baru', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () {}, // Simpan Draft
            child: const Text('Simpan draft', style: TextStyle(color: AppColors.primary)),
          )
        ],
      ),
      body: Column(
        children: [
          // --- PROGRESS BAR WIZARD ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: List.generate(6, (index) {
                final isActive = index <= _currentStep;
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Langkah ${_currentStep + 1} Dari 6',
                style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // --- KONTEN FORM (Berdasarkan Step) ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildStepContent(),
            ),
          ),

          // --- TOMBOL NAVIGASI BAWAH ---
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _currentStep == 0 || _isSaving ? _cancel : () => setState(() => _currentStep--),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(_currentStep == 0 ? 'Batal' : 'Kembali', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _nextStep, // <-- Matikan tombol saat loading
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    // Tampilkan loading jika sedang menyimpan
                    child: _isSaving 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(_currentStep == 5 ? 'Simpan' : 'Lanjut', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0: // BRAND
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Pilih Brand'),
            _buildSubtitle('Siapa brand yang mau kamu ajak kerja sama?'),
            const SizedBox(height: 20),
            _buildTextField('Cari atau tambah brand baru...', _brandController, Icons.store),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary),
                  SizedBox(width: 12),
                  Expanded(child: Text('Pilih dari daftar brand yang pernah kamu ajak collab sebelumnya.', style: TextStyle(fontSize: 12))),
                ],
              ),
            )
          ],
        );
      case 1: // CAMPAIGN
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Tentang Campaign'),
            _buildSubtitle('Isi nama campaign dan fee-nya.'),
            const SizedBox(height: 20),
            _buildTextField('Nama Campaign (Cth: Promo 12.12)', _campaignController, Icons.campaign),
            const SizedBox(height: 16),
            _buildTextField('Nilai Fee (Rp)', _feeController, Icons.money, isNumber: true),
          ],
        );
      case 2: // BRIEF
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Brief & Deliverables'),
            _buildSubtitle('Apa saja yang diminta brand?'),
            const SizedBox(height: 20),
            // <-- Gunakan Controller yang baru dibuat -->
            _buildTextField('Link Brief (Google Docs)', _briefLinkController, Icons.link), 
            const SizedBox(height: 16),
            _buildTextField('Catatan Tambahan', TextEditingController(), Icons.note),
          ],
        );
      case 3: // SAMPLE
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Sample Produk'),
            _buildSubtitle('Apakah brand mengirimkan sample?'),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text('Perlu Sample Produk?', style: TextStyle(fontWeight: FontWeight.bold)),
              value: true,
              activeThumbColor: Colors.blue,
              onChanged: (val) {},
            ),
          ],
        );
      case 4: // JADWAL
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Jadwal Pengerjaan'),
            _buildSubtitle('Kapan deadline dan tanggal postingnya?'),
            const SizedBox(height: 20),
            // <-- Gunakan Controller yang baru dibuat untuk Deadline -->
            _buildTextField('Tanggal Posting / Deadline', _datePostingController, Icons.calendar_month),
            const SizedBox(height: 16),
            _buildTextField('Tanggal Laporan', TextEditingController(), Icons.insert_chart),
          ],
        );
      case 5: // BAYAR
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Sistem Pembayaran'),
            _buildSubtitle('Bagaimana sistem pembayarannya?'),
            const SizedBox(height: 20),
            // <-- Gunakan Controller yang baru dibuat -->
            _buildTextField('Termin Pembayaran (Cth: DP 50%)', _paymentTermController, Icons.payments),
            const SizedBox(height: 16),
            _buildTextField('Metode (Transfer Bank / E-Wallet)', TextEditingController(), Icons.account_balance),
          ],
        );
      default:
        return const SizedBox();
    }
  }

  Widget _buildTitle(String text) => Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary));
  Widget _buildSubtitle(String text) => Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary));
  
  Widget _buildTextField(String hint, TextEditingController controller, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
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