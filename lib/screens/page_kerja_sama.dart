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
  // Mengubah default filter utama sesuai desain (Semua, Bola di aku, Aktif, Deadline dekat)
  String _activeFilter = 'Semua';
  String _activeSubFilter = 'Aktif'; // Untuk tab aktif/selesai/arsip
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Data Dummy (Ditambah field 'paymentAmount' untuk tampilan)
  final List<Map<String, dynamic>> _allData = [
    {
      'data': KerjaSama(
        brandName: 'Glow Lab',
        campaignName: 'Review serum Ramadan',
        platform: 'TikTok',
        status: 'Berjalan',
        progress: 0.5, 
        deadline: 'Sen, 20 Nov - H+1',
        paymentStatus: 'Menunggu',
      ),
      'paymentAmount': 'Rp 3,5 Jt',
      'platforms': ['TikTok', 'Instagram'], // List platform
      'progressStep': 1, // 0: Brief, 1: Sample, 2: Konten, 3: Bayar
    },
    {
      'data': KerjaSama(
        brandName: 'Kopi Senja',
        campaignName: 'Konten 3 video',
        platform: 'Instagram',
        status: 'Berjalan',
        progress: 0.8, 
        deadline: 'Jum, 20 Nov - H+1',
        paymentStatus: 'Sample Diterima',
      ),
      'paymentAmount': 'Rp 1,8 Jt',
      'platforms': ['TikTok', 'Instagram'],
      'progressStep': 2,
    },
    {
      'data': KerjaSama(
        brandName: 'Zoya',
        campaignName: 'Jual hijab lebara',
        platform: 'Shopee',
        status: 'Macet',
        progress: 0.3, 
        deadline: 'Jum, 26 Nov - H+7',
        paymentStatus: 'Belum ditagih',
      ),
      'paymentAmount': 'Rp 2,5 Jt',
      'platforms': ['Instagram', 'Shopee'],
      'progressStep': 1,
    },
    {
      'data': KerjaSama(
        brandName: 'Nusa Snack',
        campaignName: 'Unboxing snack box',
        platform: 'TikTok',
        status: 'Menunggu',
        progress: 0.1, 
        deadline: 'Tanpa Deadline',
        paymentStatus: 'Menunggu',
      ),
      'paymentAmount': 'Rp 1,2 Jt',
      'platforms': ['TikTok'],
      'progressStep': 0,
    },
  ];

  // Fungsi Filter (Tetap mempertahankan logika asli kamu)
  List<Map<String, dynamic>> get _filteredData {
    return _allData.where((item) {
      final data = item['data'] as KerjaSama;
      final matchesSearch = data.brandName.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                            data.campaignName.toLowerCase().contains(_searchQuery.toLowerCase());
      
      // Logika filter utama
      if (_activeFilter == 'Aktif') return matchesSearch && data.status != 'Selesai';
      if (_activeFilter == 'Selesai') return matchesSearch && data.status == 'Selesai';
      
      return matchesSearch; 
    }).toList();
  }

  // --- FUNGSI DIALOG KONFIRMASI (Sesuai Desain Gambar) ---
  Future<bool?> _showDeleteConfirmation(BuildContext context, KerjaSama data) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Hapus kerja sama ${data.brandName}?', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary)),
          content: const Text(
            'Semua task, catatan, dan data pembayaran di dalamnya akan terhapus dari daftar. Kamu mau menghapus permanen atau mengarsipkannya?',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            // Tombol Hapus Permanen (Merah)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true); 
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD9534F), 
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: const Text('Hapus Permanen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            // Tombol Arsipkan (Hijau Muda)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true); 
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mintGreen.withValues(alpha: 0.5),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Arsipkan', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
            // Tombol Batal
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context, false); 
                },
                child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      },
    );
  }

  // Bottom Sheet Filter Lanjutan (Diperbarui sesuai desain gambar ke-2)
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
              const Center(child: Text('Filter lanjutan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary))),
              const SizedBox(height: 24),
              
              // STATUS
              const Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  _buildFilterChipCustom('Berjalan', true),
                  _buildFilterChipCustom('Revisi', false),
                  _buildFilterChipCustom('Macet', false),
                  _buildFilterChipCustom('Menunggu brand', false),
                ],
              ),
              const SizedBox(height: 20),

              // GILIRAN SIAPA
              const Text('GILIRAN SIAPA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  _buildFilterChipCustom('Semua', true),
                  _buildFilterChipCustom('Bola di aku', false),
                  _buildFilterChipCustom('Bola di brand', false),
                ],
              ),
              const SizedBox(height: 20),

              // BRAND
              const Text('BRAND', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  _buildFilterChipCustom('Glow Lab', true),
                  _buildFilterChipCustom('Kopi Senja', false),
                  _buildFilterChipCustom('Zoya', false),
                ],
              ),
              const SizedBox(height: 20),

              // PLATFORM
              const Text('PLATFORM', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  _buildFilterChipCustom('TikTok', true),
                  _buildFilterChipCustom('Instagram', true),
                  _buildFilterChipCustom('YouTube', false),
                  _buildFilterChipCustom('Shopee', false),
                ],
              ),
              const SizedBox(height: 30),
              
              // TOMBOL TAMPILKAN
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Tampilkan 3 Kerjasama', style: TextStyle(fontWeight: FontWeight.bold)),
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
        color: isActive ? AppColors.primary.withValues(alpha: 0.8) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
      ),
      child: Text(label, style: TextStyle(color: isActive ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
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
          'Kerja Sama', 
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 22, fontFamily: 'Serif') // Font Serif disesuaikan dengan desain
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: AppColors.textPrimary), onPressed: () {}),
          IconButton(icon: const Icon(Icons.menu, color: AppColors.textPrimary), onPressed: _showFilterBottomSheet),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Arahkan ke AddDealWizard nanti
          // Navigator.push(context, MaterialPageRoute(builder: (context) => const AddDealWizard()));
        },
        backgroundColor: AppColors.mintGreen, // Sesuai desain gambar (hijau)
        foregroundColor: AppColors.textPrimary,
        elevation: 2,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
      body: Column(
        children: [
          // --- SEARCH BAR ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              height: 45,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), border: Border.all(color: AppColors.border)),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Cari brand atau campaign',
                  hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  prefixIcon: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          // --- FILTER UTAMA (Semua, Bola di aku, Aktif, Deadline dekat) ---
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _buildMainFilterChip('Semua'),
                _buildMainFilterChip('Bola di aku'),
                _buildMainFilterChip('Aktif'),
                _buildMainFilterChip('Deadline dekat'),
              ],
            ),
          ),

          // --- FILTER SUB (Aktif, Selesai, Arsip, Dari) ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _buildSubFilterChip('Aktif', '6'),
                const SizedBox(width: 8),
                _buildSubFilterChip('Selesai', '2'),
                const SizedBox(width: 8),
                _buildSubFilterChip('Arsip', '1'),
                const Spacer(),
                const Text('Dari', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Text('4 Kerja sama', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Spacer(),
                Text('Urut: paling mendesak', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),

          // --- LIST KERJA SAMA / EMPTY STATE ---
          Expanded(
            child: displayedData.isEmpty 
              ? _buildEmptyState() 
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100, top: 8),
                  itemCount: displayedData.length,
                  itemBuilder: (context, index) {
                    final item = displayedData[index];
                    return _buildSwipeableCard(context, item);
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainFilterChip(String label) {
    final isActive = _activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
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

  Widget _buildSubFilterChip(String label, String count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: AppColors.border, shape: BoxShape.circle),
            child: Text(count, style: const TextStyle(fontSize: 9, color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  // --- EMPTY STATE (Disesuaikan dengan desain gambar ke-3) ---
  Widget _buildEmptyState() {
    bool isArsip = _activeSubFilter == 'Arsip'; // Logika untuk bedain tampilan aktif vs arsip
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(
                isArsip ? Icons.inventory_2_outlined : Icons.assignment_outlined, 
                size: 60, color: AppColors.textPrimary
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isArsip ? 'Arsip masih kosong' : 'Belum ada kerja sama aktif', 
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)
            ),
            const SizedBox(height: 8),
            Text(
              isArsip 
                ? 'Kerja sama yang kamu arsipkan muncul di sini dan bisa dikembalikan kapan saja.' 
                : 'Mulai dari nama brand saja, sisanya bisa kamu lengkapi nanti.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            ),
            if (!isArsip) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Tambah Kerjasama', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ]
          ],
        ),
      ),
    );
  }

  // --- SWIPEABLE CARD (Dipercantik Sesuai Desain) ---
  Widget _buildSwipeableCard(BuildContext context, Map<String, dynamic> item) {
    final data = item['data'] as KerjaSama;
    
    return Dismissible(
      key: Key(data.brandName),
      background: _buildSwipeBackground(Alignment.centerLeft, const Color(0xFFD9534F), Icons.delete, 'Hapus'),
      secondaryBackground: _buildSwipeBackground(Alignment.centerRight, AppColors.mintGreen, Icons.archive, 'Arsip'),
      
      confirmDismiss: (direction) async {
        final result = await _showDeleteConfirmation(context, data);
        return result ?? false; 
      },
      
      onDismissed: (direction) {
        setState(() {
          _allData.remove(item);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${data.brandName} dipindah ke arsip / dihapus'),
            backgroundColor: AppColors.textPrimary,
          ),
        );
      },
      
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailKerjaSama(data: data))),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16), 
              border: Border.all(color: AppColors.border)
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BARIS 1: Brand, Campaign, Platform Icons, Status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Box
                    Container(
                      width: 50, height: 50,
                      decoration: BoxDecoration(color: AppColors.mintGreen.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.storefront, color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 12),
                    
                    // Info Brand & Campaign
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data.brandName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          Text(data.campaignName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          
                          // Ikon Platform (Dummy)
                          Row(
                            children: item['platforms'].map<Widget>((platform) {
                              return Container(
                                margin: const EdgeInsets.only(right: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(4)),
                                child: Text(platform[0], style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)), // Ambil huruf depan
                              );
                            }).toList(),
                          )
                        ],
                      ),
                    ),
                    
                    // Status Badge & Deadline
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                          child: Text(data.status, style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 10, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(data.deadline, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
                
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                
                // BARIS 2: Progress Steps (Brief -> Sample -> Konten -> Bayar)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStep('Brief', item['progressStep'] >= 0),
                    _buildLine(item['progressStep'] >= 1),
                    _buildStep('Sample', item['progressStep'] >= 1),
                    _buildLine(item['progressStep'] >= 2),
                    _buildStep('Konten', item['progressStep'] >= 2),
                    _buildLine(item['progressStep'] >= 3),
                    _buildStep('Bayar', item['progressStep'] >= 3),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // BARIS 3: Status Pembayaran & Nominal
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: data.paymentStatus == 'Menunggu' ? AppColors.softYellow : AppColors.mintGreen, 
                        borderRadius: BorderRadius.circular(6)
                      ),
                      child: Text(data.paymentStatus, style: const TextStyle(fontSize: 10, color: AppColors.textPrimary)),
                    ),
                    Text(item['paymentAmount'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper untuk Progress Steps
  Widget _buildStep(String label, bool isActive) {
    return Text(
      label, 
      style: TextStyle(
        fontSize: 10, 
        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        color: isActive ? AppColors.primary : AppColors.border
      )
    );
  }

  Widget _buildLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        color: isActive ? AppColors.primary : AppColors.border,
      ),
    );
  }

  // Background untuk Swipe
  Widget _buildSwipeBackground(Alignment alignment, Color color, IconData icon, String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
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