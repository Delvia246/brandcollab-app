import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_colors.dart';
import 'detail_pendapatan_screen.dart'; 
// TAMBAHKAN IMPORT INI
import 'package:flutter_inappwebview/flutter_inappwebview.dart'; 

class PagePembayaran extends StatefulWidget {
  const PagePembayaran({super.key});

  @override
  PagePembayaranState createState() => PagePembayaranState(); 
}

class PagePembayaranState extends State<PagePembayaran> with WidgetsBindingObserver {
  String _activeFilter = 'Semua';

  bool _isLoading = true;
  List<Map<String, dynamic>> _payments = [];
  
  double _totalPendapatan = 0;
  double _totalLunas = 0;
  double _totalPending = 0;

  bool _isProcessingPayment = false;
  int? _processingDealId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); 
    _fetchPayments(); 
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _fetchPayments();
    }
  }

  void refreshData() {
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    setState(() => _isLoading = true);
    
    final prefs = await SharedPreferences.getInstance();
    int userId = prefs.getInt('user_id') ?? 1;

    try {
      final response = await http.get(
        Uri.parse('http://localhost/brandcollab-app/backend/get_deals.php?user_id=$userId')
      );
      
      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        List deals = data['data'];
        
        double totalAll = 0;
        double totalLunas = 0;
        double totalPending = 0;
        List<Map<String, dynamic>> fetchedPayments = [];

        for (var item in deals) {
          String rawAmount = item['payment_amount']?.toString() ?? 'Rp 0';
          double amount = _parseRupiah(rawAmount);
          
          String status = item['payment_status']?.toString() ?? 'Menunggu';

          totalAll += amount;
          if (status == 'Lunas') {
            totalLunas += amount;
          } else if (status == 'Menunggu') {
            totalPending += amount;
          }

          Color statusColor = AppColors.softYellow; 
          if (status == 'Lunas') statusColor = AppColors.mintGreen;
          if (status == 'Belum Ditagih') statusColor = const Color(0xFFFFD6D6);

          fetchedPayments.add({
            'id': item['id'], 
            'brand': item['brand_name'],
            'campaign': item['campaign_name'],
            'amount': rawAmount,
            'status': status,
            'date': item['deadline'] ?? '-',
            'color': statusColor,
          });
        }

        setState(() {
          _payments = fetchedPayments;
          _totalPendapatan = totalAll;
          _totalLunas = totalLunas;
          _totalPending = totalPending;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print("Error fetch pembayaran: $e");
    }
  }

  double _parseRupiah(String amountStr) {
    if (amountStr.isEmpty) return 0;
    String cleaned = amountStr.toLowerCase().replaceAll('rp', '').replaceAll(' ', '').replaceAll('.', '').replaceAll(',', '.');
    double multiplier = 1;
    if (cleaned.contains('jt')) {
      multiplier = 1000000;
      cleaned = cleaned.replaceAll('jt', '');
    } else if (cleaned.contains('k')) {
      multiplier = 1000;
      cleaned = cleaned.replaceAll('k', '');
    }
    double val = double.tryParse(cleaned) ?? 0;
    return val * multiplier;
  }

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

  // --- FUNGSI BARU: MENGGUNAKAN INAPPWEBVIEW ---
  Future<void> _bayarMidtrans(String brandName, double amount, int dealId) async {
    setState(() {
      _isProcessingPayment = true;
      _processingDealId = dealId;
    });

    String orderId = "ORDER-${DateTime.now().millisecondsSinceEpoch}";

    try {
      final response = await http.post(
        Uri.parse('http://localhost/brandcollab-app/backend/create_payment.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "order_id": orderId,
          "gross_amount": amount.toInt(),
          "deal_id": dealId, 
        }),
      );

      final data = jsonDecode(response.body);
      
      if (data['redirect_url'] != null) {
        // --- MUNCULKAN JENDELA MENGAMBANG WEBVIEW ---
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                appBar: AppBar(
                  title: const Text('Pembayaran Midtrans'),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                body: InAppWebView(
                  initialUrlRequest: URLRequest(url: WebUri(data['redirect_url'])),
                  
                  // 1. Cegat jika ada URL yang mengarah ke status sukses
                  shouldOverrideUrlLoading: (controller, navigationAction) async {
                    final uri = navigationAction.request.url;
                    if (uri != null) {
                      if (uri.toString().contains('transaction_status=settlement') || 
                          uri.toString().contains('status_code=200')) {
                        if (mounted) {
                          Navigator.pop(context); 
                          _fetchPayments(); 
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Pembayaran Berhasil!'), backgroundColor: Colors.green),
                          );
                        }
                        return NavigationActionPolicy.CANCEL; 
                      }
                    }
                    return NavigationActionPolicy.ALLOW;
                  },

                  // 2. Deteksi halaman "Payment successful" dan tutup otomatis
                  onLoadStop: (controller, url) async {
                    if (url != null) {
                      // Jika URL mengandung status sukses
                      if (url.toString().contains('transaction_status=settlement') || url.toString().contains('status_code=200')) {
                        // Beri jeda 1.5 detik agar user sempat melihat tulisan "Payment successful"
                        Future.delayed(const Duration(milliseconds: 1500), () {
                          if (mounted && Navigator.canPop(context)) {
                            Navigator.pop(context); // Tutup WebView
                            _fetchPayments(); // Refresh data menjadi Lunas
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pembayaran Berhasil!'), backgroundColor: Colors.green),
                            );
                          }
                        });
                      } else {
                        // Trik tambahan: Cek teks di dalam halaman jika URL tidak jelas
                        String? result = await controller.evaluateJavascript(
                          source: "document.body.innerText.includes('Payment successful') || document.body.innerText.includes('You can now close this page')"
                        );
                        
                        if (result == 'true') {
                          Future.delayed(const Duration(milliseconds: 1500), () {
                            if (mounted && Navigator.canPop(context)) {
                              Navigator.pop(context);
                              _fetchPayments();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Pembayaran Berhasil!'), backgroundColor: Colors.green),
                              );
                            }
                          });
                        }
                      }
                    }
                  },
                ),
              ),
            ),
          );
        }
      } else {
        String errorMsg = data['error_messages'] != null 
            ? data['error_messages'][0] 
            : 'Gagal membuat transaksi.';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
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
      if (mounted) {
        setState(() {
          _isProcessingPayment = false;
          _processingDealId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredPayments = _payments.where((pay) {
      if (_activeFilter == 'Semua') return true;
      return pay['status'] == _activeFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Pembayaran', 
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: AppColors.textPrimary),
            onPressed: () {},
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 120), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailPendapatanScreen(
                        totalPendapatan: _totalPendapatan,
                        totalLunas: _totalLunas,
                      ),
                    ),
                  );
                  
                  if (result == true) {
                    _fetchPayments();
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFD19CA9),
                        AppColors.primary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Pendapatan', style: TextStyle(color: Colors.white70, fontSize: 14)),
                          Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_formatRupiah(_totalPendapatan), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.mintGreen, size: 16),
                          const SizedBox(width: 6),
                          Text('${_formatRupiah(_totalLunas)} Lunas', style: const TextStyle(color: Colors.white, fontSize: 12)),
                          const SizedBox(width: 16),
                          const Icon(Icons.schedule, color: AppColors.softYellow, size: 16),
                          const SizedBox(width: 6),
                          Text('${_formatRupiah(_totalPending)} Pending', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua'),
                  _buildFilterChip('Lunas'),
                  _buildFilterChip('Menunggu'),
                  _buildFilterChip('Belum Ditagih'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Riwayat Tagihan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (filteredPayments.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Text('Tidak ada data pembayaran.', style: TextStyle(color: AppColors.textSecondary)),
                ),
              )
            else
              ...filteredPayments.map((pay) => _buildPaymentCard(pay)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isActive = _activeFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> pay) {
    int currentDealId = int.tryParse(pay['id'].toString()) ?? 0;
    bool isThisCardLoading = _isProcessingPayment && _processingDealId == currentDealId;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.receipt_long, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pay['brand'], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(pay['campaign'], style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(pay['date'], style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                )
              ],
            ),
          ),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(pay['amount'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pay['color'],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  pay['status'],
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              
              if (pay['status'] != 'Lunas') ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: isThisCardLoading ? null : () {
                      double amount = _parseRupiah(pay['amount'].toString());
                      if (amount > 0 && currentDealId > 0) {
                        _bayarMidtrans(pay['brand'], amount, currentDealId);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Nominal atau ID tidak valid untuk pembayaran.'), backgroundColor: Colors.red),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: isThisCardLoading 
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Bayar', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ]
            ],
          )
        ],
      ),
    );
  }
}