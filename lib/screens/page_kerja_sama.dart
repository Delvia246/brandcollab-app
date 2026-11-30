import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'detail_kerja_sama.dart';
import '../models/kerja_sama_model.dart';

class PageKerjaSama extends StatefulWidget {
  const PageKerjaSama({super.key});

  @override
  State<PageKerjaSama> createState() => _PageKerjaSamaState();
}

class _PageKerjaSamaState extends State<PageKerjaSama> {
  String _activeFilter = 'Minggu';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Data Dummy (Bisa ditambah/hapus)
  final List<KerjaSama> _allData = [
    KerjaSama(
      brandName: 'Glow Lab',
      campaignName: 'Review serum Glow Lab',
      platform: 'TikTok',
      status: 'Berjalan',
      progress: 0.4, 
      deadline: 'Sen, 4 Des',
      paymentStatus: 'DP 50%',
    ),
    KerjaSama(
      brandName: 'Skintific',
      campaignName: 'Promo 12.12',
      platform: 'Instagram',
      status: 'Selesai',
      progress: 1.0, 
      deadline: 'Selesai',
      paymentStatus: 'Lunas',
    ),
    KerjaSama(
      brandName: 'Somethinc',
      campaignName: 'Launching Produk',
      platform: 'YouTube',
      status: 'Berjalan',
      progress: 0.2, 
      deadline: 'Jum, 8 Des',
      paymentStatus: 'Belum Ditagih',
    ),
  ];

  // Fungsi untuk memfilter data berdasarkan pencarian & chip
  List<KerjaSama> get _filteredData {
    return _allData.where((item) {
      final matchesSearch = item.brandName.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                            item.campaignName.toLowerCase().contains(_searchQuery.toLowerCase());
      
      if (_activeFilter == 'Selesai') {
        return matchesSearch && item.status == 'Selesai';
      }
      return matchesSearch; 
    }).toList();
  }

  // --- FUNGSI DIALOG KONFIRMASI (FINAL) ---
  Future<bool?> _showDeleteConfirmation(BuildContext context, KerjaSama data) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Hapus kerja sama ${data.brandName}?', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary)),
          content: const Text(
            'Semua data, brief, dan riwayat pembayaran akan ikut terhapus. Tindakan ini tidak bisa dibatalkan.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          actions: [
            // Tombol Hapus Permanen (Merah)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true); // Return TRUE -> Hapus
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD9534F), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: const Text('Hapus Permanen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            // Tombol Arsipkan (Hijau)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context, true); // Return TRUE -> Hapus dari list aktif (arsip)
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.mintGreen),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Arsipkan', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
            // Tombol Batal
            TextButton(
              onPressed: () {
                Navigator.pop(context, false); // Return FALSE -> Kartu kembali
              },
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  // Bottom Sheet Filter Lanjutan
  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: Text('Filter Lanjutan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary))),
              const SizedBox(height: 24),
              const Text('STATUS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChipCustom('Aktif', true),
                  _buildFilterChipCustom('Selesai', false),
                  _buildFilterChipCustom('Arsip', false),
                ],
              ),
              const SizedBox(height: 20),
              const Text('PLATFORM', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChipCustom('TikTok', true),
                  _buildFilterChipCustom('Instagram', true),
                  _buildFilterChipCustom('YouTube', false),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Tampilkan 3 Kerjaan', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChipCustom(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
      ),
      child: Text(label, style: TextStyle(color: isActive ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedData = _filteredData;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Daftar Kerja Sama', 
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 20)
        ),
      ),
      body: Column(
        children: [
          // --- SEARCH BAR & FILTER ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val; // Fitur pencarian aktif
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: 'Cari brand atau campaign...',
                        hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        prefixIcon: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Tombol Filter Lanjutan
                GestureDetector(
                  onTap: _showFilterBottomSheet,
                  child: Container(
                    height: 45, width: 45,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: const Icon(Icons.tune, color: AppColors.textPrimary),
                  ),
                )
              ],
            ),
          ),

          // --- FILTER CHIPS ATAS ---
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            child: Row(
              children: [
                _buildFilterChip('Minggu'),
                _buildFilterChip('Bulan ini'),
                _buildFilterChip('Selesai'),
              ],
            ),
          ),

          // --- LIST KERJA SAMA / EMPTY STATE ---
          Expanded(
            child: displayedData.isEmpty 
              ? _buildEmptyState() 
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 120, top: 10),
                  itemCount: displayedData.length,
                  itemBuilder: (context, index) {
                    final data = displayedData[index];
                    return _buildSwipeableCard(context, data);
                  },
                ),
          ),
        ],
      ),
    );
  }

  // --- EMPTY STATE ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100, height: 100,
            decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
            child: const Icon(Icons.assignment_outlined, size: 50, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          const Text('Belum ada kerja sama aktif', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('Mulai dari manis dengan tawaran brand yang kamu terima.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Tambah Kerja Sama', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isActive = _activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: TextStyle(color: isActive ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }

  // --- SWIPEABLE CARD (FINAL) ---
  Widget _buildSwipeableCard(BuildContext context, KerjaSama data) {
    return Dismissible(
      key: Key(data.brandName),
      background: _buildSwipeBackground(Alignment.centerLeft, const Color(0xFFD9534F), Icons.delete, 'Hapus'),
      secondaryBackground: _buildSwipeBackground(Alignment.centerRight, AppColors.mintGreen, Icons.archive, 'Arsip'),
      
      // KUNCI UTAMA: Menunggu hasil dialog (true/false)
      confirmDismiss: (direction) async {
        final result = await _showDeleteConfirmation(context, data);
        return result ?? false; 
      },
      
      // Jika user memilih Hapus/Arsip
      onDismissed: (direction) {
        setState(() {
          _allData.remove(data);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${data.brandName} berhasil dihapus/diarsipkan'),
            backgroundColor: AppColors.mintGreen,
          ),
        );
      },
      
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailKerjaSama(data: data))),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 45, height: 45,
                          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.storefront, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data.brandName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                            Text(data.campaignName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: data.status == 'Selesai' ? AppColors.mintGreen : AppColors.softYellow, borderRadius: BorderRadius.circular(12)),
                      child: Text(data.status, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Progress', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    Text('${(data.progress * 100).toInt()}%', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: data.progress, backgroundColor: AppColors.primaryLight, valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary), minHeight: 8),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(data.deadline, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                    Text(data.paymentStatus, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: data.paymentStatus == 'Lunas' ? AppColors.mintGreen : AppColors.primary)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Background untuk Swipe
  Widget _buildSwipeBackground(Alignment alignment, Color color, IconData icon, String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alignment == Alignment.centerLeft) ...[
            const Icon(Icons.delete, color: Colors.white),
            const SizedBox(width: 8),
            const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ] else ...[
            const Text('Arsip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            const Icon(Icons.archive, color: Colors.white),
          ]
        ],
      ),
    );
  }
}