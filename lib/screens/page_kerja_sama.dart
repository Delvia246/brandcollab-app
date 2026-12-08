import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/app_colors.dart';
import 'detail_kerja_sama.dart';
import '../models/kerja_sama_model.dart';
import 'add_deal_wizard.dart'; 

class PageKerjaSama extends StatefulWidget {
  const PageKerjaSama({super.key});

  @override
  State<PageKerjaSama> createState() => _PageKerjaSamaState();
}

class _PageKerjaSamaState extends State<PageKerjaSama> {
  String _activeFilter = 'Semua';
  String _activeSubFilter = 'Aktif'; 
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<String> _selectedStatusFilter = []; 
  List<String> _selectedPlatformFilter = []; 

  bool _isLoading = true;
  List<Map<String, dynamic>> _dealsData = []; 

  @override
  void initState() {
    super.initState();
    _fetchDeals(); 
  }

  Future<void> _fetchDeals() async {
    setState(() => _isLoading = true);

    String url = "http://localhost/brandcollab-app/backend/get_deals.php";

    try {
      final response = await http.get(Uri.parse(url));
      final jsonResponse = jsonDecode(response.body);

      if (jsonResponse['status'] == 'success') {
        List<dynamic> data = jsonResponse['data'];
        
        setState(() {
          _dealsData = data.map((item) {
            int step = int.tryParse(item['progress_step'].toString()) ?? 0;
            
            // PERBAIKAN: Konversi is_archived agar aman dari tipe String maupun Int dari MySQL
            bool isArchived = item['is_archived']?.toString() == '1' || item['is_archived'] == 1;

            return {
              'id': item['id'], 
              'data': KerjaSama(
                id: int.tryParse(item['id'].toString()) ?? 0, // <-- TAMBAHAN ID
                brandName: item['brand_name'] ?? 'Unknown',
                campaignName: item['campaign_name'] ?? 'Tanpa Judul',
                platform: item['platform'] ?? 'TikTok',
                status: item['status'] ?? 'Berjalan',
                progress: step / 3.0, 
                deadline: item['deadline'] ?? '-',
                paymentStatus: item['payment_status'] ?? 'Menunggu',
              ),
              'paymentAmount': item['payment_amount'] ?? 'Rp 0',
              'platforms': [item['platform'] ?? 'TikTok'], 
              'progressStep': step, 
              'isArchived': isArchived, 
            };
          }).toList();
        });
      }
    } catch (e) {
      print("Error mengambil data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- LOGIKA FILTER LOKAL (SUDAH DISEMPURNAKAN) ---
  List<Map<String, dynamic>> get _filteredData {
    return _dealsData.where((item) {
      final data = item['data'] as KerjaSama;
      final isArchived = item['isArchived'] as bool;
      
      // 1. Filter Search Bar
      final matchesSearch = data.brandName.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                            data.campaignName.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesSearch) return false;

      // 2. Filter Sub (Aktif, Selesai, Arsip)
      if (_activeSubFilter == 'Aktif' && (data.status == 'Selesai' || isArchived)) return false;
      if (_activeSubFilter == 'Selesai' && (data.status != 'Selesai' || isArchived)) return false;
      if (_activeSubFilter == 'Arsip' && !isArchived) return false;

      // 3. FILTER ATAS (Semua, Bola di aku, Aktif, Deadline dekat)
      if (_activeFilter == 'Aktif') {
        if (data.status == 'Selesai' || isArchived) return false;
      } else if (_activeFilter == 'Bola di aku') {
        // Logika: Tampilkan yang statusnya 'Menunggu' atau 'Revisi' (Bola di user)
        if (data.status != 'Menunggu' && data.status != 'Revisi') return false;
      } else if (_activeFilter == 'Deadline dekat') {
        // Logika: Tampilkan yang punya deadline dan belum selesai
        if (data.deadline == '-' || data.deadline == 'Tanpa Deadline' || data.status == 'Selesai') return false;
      }

      // 4. Filter Lanjutan (Status)
      if (_selectedStatusFilter.isNotEmpty && !_selectedStatusFilter.contains(data.status)) return false;

      // 5. Filter Lanjutan (Platform)
      if (_selectedPlatformFilter.isNotEmpty) {
        bool hasPlatform = (item['platforms'] as List).any((p) => _selectedPlatformFilter.contains(p));
        if (!hasPlatform) return false;
      }
      
      return true; 
    }).toList();
  }

  int _getCount(String type) {
    if (type == 'Aktif') return _dealsData.where((e) => (e['data'] as KerjaSama).status != 'Selesai' && e['isArchived'] != true).length;
    if (type == 'Selesai') return _dealsData.where((e) => (e['data'] as KerjaSama).status == 'Selesai' && e['isArchived'] != true).length;
    if (type == 'Arsip') return _dealsData.where((e) => e['isArchived'] == true).length;
    return 0;
  }

  Future<String?> _showDeleteConfirmation(BuildContext context, KerjaSama data) {
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Kelola ${data.brandName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary)),
          content: const Text('Pilih tindakan untuk data ini. Menghapus akan menghilangkannya permanen dari database.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, 'hapus'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD9534F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Hapus Permanen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, 'arsip'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.mintGreen.withValues(alpha: 0.5), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Arsipkan', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: TextButton(onPressed: () => Navigator.pop(context, 'batal'), child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold))),
            ),
          ],
        );
      },
    );
  }

  Future<void> _executeAction(int id, String action) async {
    try {
      await http.post(
        Uri.parse("http://localhost/brandcollab-app/backend/action_deal.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id, "action": action}),
      );
      _fetchDeals();
    } catch (e) {
      print("Error action: $e");
    }
  }

  void _showFilterBottomSheet() {
    List<String> tempStatus = List.from(_selectedStatusFilter);
    List<String> tempPlatform = List.from(_selectedPlatformFilter);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Filter lanjutan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      TextButton(
                        onPressed: () => setModalState(() { tempStatus.clear(); tempPlatform.clear(); }),
                        child: const Text('Reset', style: TextStyle(color: Colors.red)),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  const Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: ['Berjalan', 'Revisi', 'Macet', 'Menunggu'].map((label) {
                      final isActive = tempStatus.contains(label);
                      return GestureDetector(
                        onTap: () => setModalState(() { isActive ? tempStatus.remove(label) : tempStatus.add(label); }),
                        child: _buildFilterChipCustom(label, isActive),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  const Text('PLATFORM', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: ['TikTok', 'Instagram', 'YouTube', 'Shopee'].map((label) {
                      final isActive = tempPlatform.contains(label);
                      return GestureDetector(
                        onTap: () => setModalState(() { isActive ? tempPlatform.remove(label) : tempPlatform.add(label); }),
                        child: _buildFilterChipCustom(label, isActive),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedStatusFilter = tempStatus;
                          _selectedPlatformFilter = tempPlatform;
                        });
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('Terapkan Filter', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildFilterChipCustom(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.white,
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
        // --- PERBAIKAN: MENGHILANGKAN TOMBOL BACK KE SPLASH SCREEN ---
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Kerja Sama', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 22, fontFamily: 'Serif')),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: AppColors.textPrimary), onPressed: () {}),
          IconButton(icon: const Icon(Icons.menu, color: AppColors.textPrimary), onPressed: _showFilterBottomSheet),
        ],
      ),
      
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AddDealWizard())).then((value) {
              if (value == true) _fetchDeals(); 
            });
          },
          backgroundColor: AppColors.primary, foregroundColor: Colors.white, elevation: 4, shape: const CircleBorder(), child: const Icon(Icons.add, size: 30),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              height: 45,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), border: Border.all(color: AppColors.border)),
              child: TextField(
                controller: _searchController, onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Cari brand atau campaign', hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  prefixIcon: Icon(Icons.search, color: AppColors.textSecondary, size: 20), border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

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

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _buildSubFilterChip('Aktif', _getCount('Aktif').toString(), 'Aktif'),
                const SizedBox(width: 8),
                _buildSubFilterChip('Selesai', _getCount('Selesai').toString(), 'Selesai'),
                const SizedBox(width: 8),
                _buildSubFilterChip('Arsip', _getCount('Arsip').toString(), 'Arsip'),
                const Spacer(),
                const Text('Dari', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Text('${displayedData.length} Kerja sama', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Spacer(),
                const Text('Urut: paling mendesak', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),

          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : displayedData.isEmpty 
                ? _buildEmptyState() 
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(left: 20, right: 20, bottom: 140, top: 8),
                    itemCount: displayedData.length,
                    itemBuilder: (context, index) => _buildSwipeableCard(context, displayedData[index]),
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
        decoration: BoxDecoration(color: isActive ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: isActive ? AppColors.primary : AppColors.border)),
        child: Text(label, style: TextStyle(color: isActive ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }

  Widget _buildSubFilterChip(String label, String count, String filterValue) {
    final isActive = _activeSubFilter == filterValue;
    return GestureDetector(
      onTap: () => setState(() => _activeSubFilter = filterValue), 
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: isActive ? AppColors.primary : AppColors.textSecondary)),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: isActive ? AppColors.primary : AppColors.border, shape: BoxShape.circle),
              child: Text(count, style: TextStyle(fontSize: 9, color: isActive ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    bool isArsip = _activeSubFilter == 'Arsip'; 
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(isArsip ? Icons.inventory_2_outlined : Icons.assignment_outlined, size: 60, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 24),
            Text(isArsip ? 'Arsip masih kosong' : 'Belum ada kerja sama aktif', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(isArsip ? 'Kerja sama yang kamu arsipkan muncul di sini.' : 'Mulai dari nama brand saja, sisanya bisa kamu lengkapi nanti.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            if (!isArsip) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddDealWizard())).then((val) { if(val==true) _fetchDeals(); }),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                child: const Text('Tambah Kerjasama', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeableCard(BuildContext context, Map<String, dynamic> item) {
    final data = item['data'] as KerjaSama;
    
    return Dismissible(
      key: Key(data.brandName + item['id'].toString()),
      background: _buildSwipeBackground(Alignment.centerLeft, const Color(0xFFD9534F), Icons.delete, 'Hapus'),
      secondaryBackground: _buildSwipeBackground(Alignment.centerRight, AppColors.mintGreen, Icons.archive, 'Arsip'),
      
      confirmDismiss: (direction) async {
        final action = await _showDeleteConfirmation(context, data);
        if (action == 'hapus') {
          await _executeAction(item['id'], 'hapus');
          return true;
        } else if (action == 'arsip') {
          await _executeAction(item['id'], 'arsip');
          return true;
        }
        return false; 
      },
      
      onDismissed: (direction) {
        setState(() => _dealsData.remove(item));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${data.brandName} berhasil diproses'), backgroundColor: AppColors.textPrimary));
      },
      
      child: Material(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailKerjaSama(data: data))),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50, height: 50,
                      decoration: BoxDecoration(color: AppColors.mintGreen.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.storefront, color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data.brandName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          Text(data.campaignName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          Row(
                            children: (item['platforms'] as List).map<Widget>((platform) {
                              return Container(
                                margin: const EdgeInsets.only(right: 4), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(4)),
                                child: Text(platform.toString()[0], style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                              );
                            }).toList(),
                          )
                        ],
                      ),
                    ),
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
                const SizedBox(height: 16), const Divider(height: 1), const SizedBox(height: 12),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: data.paymentStatus == 'Menunggu' ? AppColors.softYellow : AppColors.mintGreen, borderRadius: BorderRadius.circular(6)),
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

  Widget _buildStep(String label, bool isActive) {
    return Text(label, style: TextStyle(fontSize: 10, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, color: isActive ? AppColors.primary : AppColors.border));
  }
  Widget _buildLine(bool isActive) {
    return Expanded(child: Container(height: 2, margin: const EdgeInsets.symmetric(horizontal: 4), color: isActive ? AppColors.primary : AppColors.border));
  }
  Widget _buildSwipeBackground(Alignment alignment, Color color, IconData icon, String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)), alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alignment == Alignment.centerLeft) ...[const Icon(Icons.delete, color: Colors.white), const SizedBox(width: 8), const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))] 
          else ...[const Text('Arsip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), const SizedBox(width: 8), const Icon(Icons.archive, color: Colors.white)]
        ],
      ),
    );
  }
}