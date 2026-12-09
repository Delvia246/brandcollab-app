import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 
import 'package:shared_preferences/shared_preferences.dart'; 
import '../utils/app_colors.dart';
import 'notifikasi_screen.dart'; 
import 'detail_kerja_sama.dart'; 
import '../models/kerja_sama_model.dart'; 
import 'add_deal_wizard.dart'; 
import 'page_profil.dart'; 

class PageHariIni extends StatefulWidget {
  final String namaUser;

  const PageHariIni({super.key, required this.namaUser});

  @override
  State<PageHariIni> createState() => _PageHariIniState();
}

class _PageHariIniState extends State<PageHariIni> {
  int _activeDealsCount = 0;
  int _deadlineCount = 0;
  List<dynamic> _dealsList = []; 

  String _userRole = 'Kreator';
  String _userEmail = '';
  String _nextTaskBrand = 'Belum ada tugas';
  String _nextTaskCampaign = 'Yuk tambah kerja sama baru!';
  String _nextTaskDeadline = '-';
  int? _nextTaskId;
  String _nextTaskStatus = '';

  @override
  void initState() {
    super.initState();
    _loadUserData(); 
    _fetchDashboardData(); 
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return; // <-- TAMBAHAN
    setState(() {
      _userEmail = prefs.getString('user_email') ?? '';
      _userRole = prefs.getString('user_role') ?? 'Kreator';
    });
  }

  Future<void> _fetchDashboardData() async {
    final prefs = await SharedPreferences.getInstance();
    int userId = prefs.getInt('user_id') ?? 1; 

    try {
      final response = await http.get(
        Uri.parse('http://localhost/brandcollab-app/backend/get_deals.php?user_id=$userId')
      );
      
      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        List deals = data['data'];
        int active = 0;
        int deadlines = 0;
        
        dynamic nextDeal = deals.firstWhere(
          (d) => d['status'] != 'Selesai' && d['is_archived'] != '1', 
          orElse: () => null
        );

        for (var deal in deals) {
          String statusDeal = deal['status']?.toString() ?? '';
          String isArchived = deal['is_archived']?.toString() ?? '0';

          if (statusDeal != 'Selesai' && isArchived != '1') {
            active++;
            deadlines++; 
          }
        }

        if (mounted) {
          setState(() {
            _activeDealsCount = active;
            _deadlineCount = deadlines;
            _dealsList = deals; 
            
            if (nextDeal != null) {
              _nextTaskBrand = nextDeal['brand_name'] ?? 'Brand';
              _nextTaskCampaign = nextDeal['campaign_name'] ?? 'Campaign';
              _nextTaskDeadline = nextDeal['deadline'] ?? 'Segera';
              _nextTaskId = int.tryParse(nextDeal['id'].toString());
              _nextTaskStatus = nextDeal['status'] ?? 'Berjalan';
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetch dashboard: $e"); // <-- PERBAIKAN: print jadi debugPrint
    }
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 19) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  void _showRoleSwitcher() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ganti Mode Tampilan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Pilih tampilan aplikasi yang ingin kamu lihat.', style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.storefront, color: AppColors.primary),
                title: const Text('Masuk sebagai Brand'),
                trailing: _userRole == 'Brand' ? const Icon(Icons.check_circle, color: Colors.green) : null,
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('user_role', 'Brand');
                  if (!context.mounted) return; // <-- PERBAIKAN
                  setState(() => _userRole = 'Brand');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.person, color: AppColors.primary),
                title: const Text('Masuk sebagai Kreator'),
                trailing: _userRole == 'Kreator' ? const Icon(Icons.check_circle, color: Colors.green) : null,
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('user_role', 'Kreator');
                  if (!context.mounted) return; // <-- PERBAIKAN
                  setState(() => _userRole = 'Kreator');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleRefresh() async {
    await _fetchDashboardData(); 
    if (mounted) {
      _showSuccessMsg('Data berhasil diperbarui!');
    }
  }

  void _showSuccessMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.mintGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // --- FUNGSI _handleUpload SUDAH DIHAPUS KARENA TIDAK TERPAKAI ---

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Tambah Task Baru', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          content: TextField(
            decoration: InputDecoration(
              hintText: 'Contoh: Rekam video...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary))
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showSuccessMsg('Task berhasil ditambahkan!');
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );
  }

  void _showAddMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              
              _buildBottomSheetItem(Icons.handshake, 'Tambah Kerja Sama', () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AddDealWizard())).then((value) {
                  if (value == true) {
                    _fetchDashboardData(); 
                  }
                });
              }),
              
              _buildBottomSheetItem(Icons.task_alt, 'Tambah Task', () {
                Navigator.pop(context);
                _showAddTaskDialog(); 
              }),
              
              _buildBottomSheetItem(Icons.payments, 'Metode pembayaran', () {
                Navigator.pop(context);
                _showSuccessMsg('Silakan cek menu Pembayaran di navigasi bawah.');
              }),
              
              const Divider(),
              ListTile(
                title: const Center(
                  child: Text('Batal', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                ),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  void _showSearchDialog() {
    String searchQuery = '';
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            List<dynamic> filteredDeals = _dealsList.where((deal) {
              String brand = deal['brand_name']?.toString().toLowerCase() ?? '';
              String campaign = deal['campaign_name']?.toString().toLowerCase() ?? '';
              return brand.contains(searchQuery.toLowerCase()) || campaign.contains(searchQuery.toLowerCase());
            }).toList();

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                padding: const EdgeInsets.all(20),
                height: MediaQuery.of(context).size.height * 0.7,
                child: Column(
                  children: [
                    TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Cari nama brand atau campaign...',
                        prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      onChanged: (val) {
                        setDialogState(() => searchQuery = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: filteredDeals.isEmpty
                          ? const Center(child: Text('Data tidak ditemukan', style: TextStyle(color: AppColors.textSecondary)))
                          : ListView.builder(
                              itemCount: filteredDeals.length,
                              itemBuilder: (context, index) {
                                final deal = filteredDeals[index];
                                return ListTile(
                                  leading: const Icon(Icons.storefront, color: AppColors.primary),
                                  title: Text(deal['brand_name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text(deal['campaign_name'] ?? '-'),
                                  onTap: () {
                                    Navigator.pop(context); 
                                    
                                    final dataDetail = KerjaSama(
                                      id: int.tryParse(deal['id'].toString()) ?? 0, 
                                      brandName: deal['brand_name'] ?? 'Unknown',
                                      campaignName: deal['campaign_name'] ?? '-',
                                      platform: deal['platform'] ?? 'TikTok',
                                      status: deal['status'] ?? 'Berjalan',
                                      progress: 0.5,
                                      deadline: deal['deadline'] ?? '-',
                                      paymentStatus: deal['payment_status'] ?? 'Menunggu',
                                    );

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => DetailKerjaSama(data: dataDetail)),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAttentionDetail(String type) {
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
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 20),
              Text(
                type == 'deadline' ? 'Daftar Deadline Terdekat' : type == 'revisi' ? 'Daftar Revisi Belum Selesai' : 'Detail Sample',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              
              if (type == 'deadline') ...[
                _buildDetailItem('Glow Lab', 'Upload Draft Tiktok 1 - Hari ini 18.00'),
                _buildDetailItem('Somethinc', 'Kirim Brief Konten - Besok 12.00'),
                _buildDetailItem('Avoskin', 'Laporan Performa - Senin 08.00'),
              ] else if (type == 'revisi') ...[
                _buildDetailItem('Glow Lab', 'Hook video dipotong jadi 3 detik'),
                _buildDetailItem('Scarlett', 'Ganti musik latar bebas royalti'),
              ] else ...[
                _buildDetailItem('Avoskin', 'Paket dikirim via JNE - Resi: 12345678'),
              ],

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
          const SizedBox(height: 4),
          Text(desc, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90.0),
        child: FloatingActionButton(
          heroTag: 'fab_hari_ini', 
          onPressed: _showAddMenu,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 30),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(), 
            padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (_userEmail == 'nabila@gmail.com') {
                            _showRoleSwitcher();
                          } else {
                            Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (context) => const PageProfil()) 
                            );
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('${_getGreeting()}, ${widget.namaUser}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                if (_userEmail == 'nabila@gmail.com')
                                  const Padding(
                                    padding: EdgeInsets.only(left: 4.0),
                                    child: Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.primary),
                                  ),
                              ],
                            ),
                            Text(
                              _userEmail == 'nabila@gmail.com' 
                                  ? 'Mode: $_userRole (Klik untuk ganti)' 
                                  : 'Semua collab aman, siap gas!', 
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary.withValues(alpha: 0.8))
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _showSearchDialog, 
                          child: _buildIconBtn(Icons.search)
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
                            );
                          },
                          child: _buildIconBtn(Icons.notifications_none, hasBadge: true)
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 24),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userRole == 'Brand' 
                          ? 'Review draft untuk $_nextTaskBrand' 
                          : 'Upload draft untuk $_nextTaskBrand', 
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _nextTaskId != null 
                          ? 'Deadline: $_nextTaskDeadline. Yuk selesaikan sekarang!' 
                          : 'Belum ada tugas yang menunggu.', 
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _nextTaskId != null 
                            ? () {
                                final dataDetail = KerjaSama(
                                  id: _nextTaskId!,
                                  brandName: _nextTaskBrand,
                                  campaignName: _nextTaskCampaign,
                                  platform: 'TikTok',
                                  status: _nextTaskStatus,
                                  progress: 0.4,
                                  deadline: _nextTaskDeadline,
                                  paymentStatus: 'Menunggu',
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => DetailKerjaSama(data: dataDetail)),
                                );
                              }
                            : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                            disabledBackgroundColor: Colors.grey.shade300,
                          ),
                          child: Text(
                            _userRole == 'Brand' ? 'Review Sekarang' : 'Upload Sekarang', 
                            style: const TextStyle(fontWeight: FontWeight.bold)
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(child: _buildStatCard(_activeDealsCount.toString(), 'Kerja Sama Aktif', Icons.folder)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard(_deadlineCount.toString(), 'Deadline minggu ini', Icons.calendar_month)),
                  ],
                ),
                const SizedBox(height: 24),

                const Text('Perlu Perhatian', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                _buildInteractiveItem(Icons.error_outline, '3 deadline dalam 7 hari', Colors.orange, () => _showAttentionDetail('deadline')),
                _buildInteractiveItem(Icons.edit_note, '2 revisi belum selesai', AppColors.primary, () => _showAttentionDetail('revisi')),
                _buildInteractiveItem(Icons.inventory, 'Sample belum diterima: Kerja Sama', AppColors.textSecondary, () => _showAttentionDetail('sample')),
                
                const SizedBox(height: 24),

                const Text('Langkah Berikutnya', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _nextTaskId != null 
                      ? () {
                          final dataDetail = KerjaSama(
                            id: _nextTaskId!,
                            brandName: _nextTaskBrand,
                            campaignName: _nextTaskCampaign,
                            platform: 'TikTok',
                            status: _nextTaskStatus,
                            progress: 0.4,
                            deadline: _nextTaskDeadline,
                            paymentStatus: 'Menunggu',
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => DetailKerjaSama(data: dataDetail)),
                          );
                        }
                      : null,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16), 
                        border: Border.all(color: AppColors.border)
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _nextTaskId != null 
                                ? '$_nextTaskBrand: $_nextTaskCampaign' 
                                : 'Belum ada kerja sama', 
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)
                            )
                          ),
                          Text('Lihat', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconBtn(IconData icon, {bool hasBadge = false}) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
        if (hasBadge)
          Positioned(
            right: 8, top: 8,
            child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
          )
      ],
    );
  }

  Widget _buildStatCard(String count, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: 12),
          Text(count, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildInteractiveItem(IconData icon, String text, Color iconColor, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        splashColor: AppColors.primaryLight,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
              const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}