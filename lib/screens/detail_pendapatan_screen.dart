import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Untuk format input angka
import '../utils/app_colors.dart';

class DetailPendapatanScreen extends StatefulWidget {
  final double totalPendapatan;
  final double totalLunas;

  const DetailPendapatanScreen({
    super.key, 
    required this.totalPendapatan, 
    required this.totalLunas
  });

  @override
  State<DetailPendapatanScreen> createState() => _DetailPendapatanScreenState();
}

class _DetailPendapatanScreenState extends State<DetailPendapatanScreen> {
  bool _isWithdrawing = false;
  double _saldoSaatIni = 0;
  final TextEditingController _nominalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _saldoSaatIni = widget.totalLunas;
  }

  // Fungsi format Rupiah
  String _formatRupiah(double number) {
    if (number == 0) return 'Rp 0';
    String str = number.toInt().toString();
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      result = str[i] + result;
      count++;
      if (count == 3 && i != 0) {
        result = '.' + result;
        count = 0;
      }
    }
    return 'Rp $result';
  }

  void _tarikKeRekening() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Konfirmasi Penarikan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Masukkan nominal yang ingin ditarik:', style: TextStyle(fontSize: 13)),
              const SizedBox(height: 12),
              TextField(
                controller: _nominalController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  prefixText: 'Rp ',
                  hintText: '0',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 8),
              Text('Maksimal: ${_formatRupiah(_saldoSaatIni)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _nominalController.clear();
                Navigator.pop(context);
              },
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                double nominal = double.tryParse(_nominalController.text) ?? 0;
                if (nominal <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nominal tidak valid!'), backgroundColor: Colors.red));
                  return;
                }
                if (nominal > _saldoSaatIni) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saldo tidak mencukupi!'), backgroundColor: Colors.red));
                  return;
                }
                
                Navigator.pop(context);
                _prosesPenarikan(nominal);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Tarik Sekarang'),
            ),
          ],
        );
      }
    );
  }

  Future<void> _prosesPenarikan(double nominal) async {
    setState(() => _isWithdrawing = true);
    
    // Simulasi loading API (Nanti ini bisa diganti dengan pemanggilan API PHP)
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _saldoSaatIni -= nominal; // Saldo berkurang!
        _isWithdrawing = false;
        _nominalController.clear();
      });
      
      // Tampilkan Dialog Sukses
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: AppColors.mintGreen, size: 80),
                const SizedBox(height: 16),
                const Text('Penarikan Berhasil!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Dana sebesar ${_formatRupiah(nominal)} sedang diproses ke rekening BCA kamu.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); 
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Selesai'),
                ),
              )
            ],
          );
        }
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Pendapatan', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Kartu Saldo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo Siap Ditarik', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  // GUNAKAN FUNGSI FORMAT RUPIAH
                  Text(_formatRupiah(_saldoSaatIni), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isWithdrawing || _saldoSaatIni == 0 ? null : _tarikKeRekening,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isWithdrawing 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2))
                        : const Text('Tarik ke Rekening', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Riwayat Penarikan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: ListView(
                children: [
                  _buildRiwayatItem('Penarikan ke BCA', '12 Des 2026, 10:00', 'Rp 5.000.000', 'Berhasil'),
                  _buildRiwayatItem('Penarikan ke BCA', '28 Nov 2026, 14:30', 'Rp 3.500.000', 'Berhasil'),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRiwayatItem(String title, String date, String amount, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(date, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.mintGreen, borderRadius: BorderRadius.circular(4)),
                child: Text(status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              )
            ],
          )
        ],
      ),
    );
  }
}