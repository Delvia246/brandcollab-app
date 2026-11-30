import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class PagePembayaran extends StatefulWidget {
  const PagePembayaran({super.key});

  @override
  State<PagePembayaran> createState() => _PagePembayaranState();
}

class _PagePembayaranState extends State<PagePembayaran> {
  // State untuk filter
  String _activeFilter = 'Semua';

  // Data Dummy Pembayaran
  final List<Map<String, dynamic>> _payments = [
    {
      'brand': 'Skintific',
      'campaign': 'Promo 12.12',
      'amount': 'Rp 3.500.000',
      'status': 'Lunas',
      'date': '12 Nov 2026',
      'color': AppColors.mintGreen,
    },
    {
      'brand': 'Glow Lab',
      'campaign': 'Review Serum',
      'amount': 'Rp 1.750.000',
      'status': 'Menunggu',
      'date': 'Sen, 4 Des',
      'color': AppColors.softYellow,
    },
    {
      'brand': 'Somethinc',
      'campaign': 'Launching Produk',
      'amount': 'Rp 2.000.000',
      'status': 'Belum Ditagih',
      'date': 'Jum, 8 Des',
      'color': const Color(0xFFFFD6D6), // Merah muda pudar
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Logika Filter
    List<Map<String, dynamic>> filteredPayments = _payments.where((pay) {
      if (_activeFilter == 'Semua') return true;
      return pay['status'] == _activeFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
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
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 120), // Spasi navbar
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- KARTU RINGKASAN (SUMMARY CARD) ---
            Container(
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
                  const Text('Total Pendapatan', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  const Text('Rp 5.250.000', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.mintGreen, size: 16),
                      const SizedBox(width: 6),
                      const Text('Rp 3.500.000 Lunas', style: TextStyle(color: Colors.white, fontSize: 12)),
                      const SizedBox(width: 16),
                      const Icon(Icons.schedule, color: AppColors.softYellow, size: 16),
                      const SizedBox(width: 6),
                      const Text('Rp 1.750.000 Pending', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- FILTER CHIPS ---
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

            // --- LIST TAGIHAN ---
            const Text('Riwayat Tagihan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            
            if (filteredPayments.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Text('Tidak ada data pembayaran.', style: TextStyle(color: AppColors.textSecondary)),
                ),
              )
            else
              // PERBAIKAN: Hapus .toList() di sini
              ...filteredPayments.map((pay) => _buildPaymentCard(pay)),
          ],
        ),
      ),
    );
  }

  // Widget Filter Chip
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

  // Widget Kartu Tagihan
  Widget _buildPaymentCard(Map<String, dynamic> pay) {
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
          // Ikon
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.receipt_long, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          
          // Info Brand & Campaign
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
          
          // Nominal & Status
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
            ],
          )
        ],
      ),
    );
  }
}