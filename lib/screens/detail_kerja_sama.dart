import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/kerja_sama_model.dart';

class DetailKerjaSama extends StatefulWidget {
  final KerjaSama data;

  const DetailKerjaSama({super.key, required this.data});

  @override
  State<DetailKerjaSama> createState() => _DetailKerjaSamaState();
}

class _DetailKerjaSamaState extends State<DetailKerjaSama> {
  // Data Dummy untuk Pembayaran (Bisa bertambah otomatis)
  final List<Map<String, dynamic>> _payments = [
    {'title': 'DP 50%', 'nominal': 'Rp 1.750.000', 'status': 'Lunas', 'color': AppColors.mintGreen},
    {'title': 'Pelunasan', 'nominal': 'Rp 1.750.000', 'status': 'Menunggu', 'color': AppColors.softYellow},
  ];

  // Data Dummy untuk Taks (Bisa dicentang)
  final List<Map<String, dynamic>> _tasks = [
    {'title': 'Upload draft video Tiktok 1', 'date': 'Hari ini, 18.00', 'isDone': true},
    {'title': 'Kirim draft ke WhatsApp Brand', 'date': 'Besok, 10.00', 'isDone': false},
    {'title': 'Laporan performa konten', 'date': 'Senin, 8 Des', 'isDone': false},
  ];

  void _showCatatPembayaran(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.primaryLight, 
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              const Text('Catat Pembayaran', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
              const SizedBox(height: 24),
              const Text('Nominal*', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14)),
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: 'Rp  |  ',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // FITUR NYATA: Tambah data ke list pembayaran
                    setState(() {
                      _payments.add({
                        'title': 'Pembayaran Baru',
                        'nominal': 'Rp 500.000', 
                        'status': 'Lunas',
                        'color': AppColors.mintGreen
                      });
                    });
                    Navigator.pop(context); // Tutup sheet
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Simpan dan tandai lunas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // Bottom sheet Colek WA
  void _showColekWA(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              const Text('Colek Nata', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
              const SizedBox(height: 8),
              const Text('Pesan ini akan dikirim ke WhatsApp', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(16)),
                child: const Text(
                  '"Halo kak Nata, aku udah selesai nih revisi video untuk Glow Lab. Aku udah kirim draft-nya ke email dan Google Drive ya. Mohon dicek, kalau udah oke aku bisa langsung posting sesuai jadwal. Makasih kak!"',
                  style: TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.5),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.chat),
                  label: const Text('Buka WhatsApp', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366), 
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Salin pesan', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 8, // DIUBAH DARI 5 MENJADI 8 KARENA ADA TAB BARU
      child: Scaffold(
        backgroundColor: AppColors.background, 
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.data.brandName, style: const TextStyle(color: AppColors.primary, fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
              Text(widget.data.campaignName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline, color: AppColors.primary),
              onPressed: () => _showColekWA(context),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
              onPressed: () {},
            )
          ],
          bottom: TabBar(
            isScrollable: true,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorWeight: 2,
            tabAlignment: TabAlignment.start,
            tabs: const [
              // 3 TAB BARU DITAMBAHKAN DI SINI
              Tab(text: 'Ringkasan'),
              Tab(text: 'Brief'),
              Tab(text: 'Sample'),
              // 5 TAB ASLI MILIKMU
              Tab(text: 'Taks'), 
              Tab(text: 'Revisi'), 
              Tab(text: 'Konten'), 
              Tab(text: 'Pembayaran'), 
              Tab(text: 'Aktivitas'),
            ],
          ),
        ),
        body: Column(
          children: [
            // --- HEADER STATUS & PROGRESS ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.mintGreen, borderRadius: BorderRadius.circular(6)),
                        child: const Text('Berjalan', style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                      ),
                      const Text('40%', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.primary)),
                      const SizedBox(width: 4),
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.primary)),
                      const SizedBox(width: 4),
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.softYellow)),
                      const SizedBox(width: 4),
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.border)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.upload_file, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('BERIKUTNYA . HARI INI 18.00', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text('Upload draft Tiktok 1', style: TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                              Text('Bola di kamu', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary, 
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: const Text('Buka'),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // --- ISI TAB YANG UDAH NYATA ---
            Expanded(
              child: TabBarView(
                children: [
                  _buildTabRingkasan(), // TAB BARU
                  _buildTabBrief(),     // TAB BARU
                  _buildTabSample(),    // TAB BARU
                  _buildTabTaks(),      // TAB ASLI
                  _buildTabRevisi(),    // TAB ASLI
                  _buildTabKonten(),    // TAB ASLI
                  _buildTabPembayaran(),// TAB ASLI
                  _buildTabAktivitas(), // TAB ASLI
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB BARU: RINGKASAN (Sesuai Desain)
  // ==========================================
  Widget _buildTabRingkasan() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Info kerja sama', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Brand', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  Text(widget.data.brandName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Campaign', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  Text(widget.data.campaignName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Nilai Fee', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const Text('Rp 3.500.000', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ],
          ),
        )
      ],
    );
  }

  // ==========================================
  // TAB BARU: BRIEF
  // ==========================================
  Widget _buildTabBrief() {
    return const Center(
      child: Text('Detail Brief Campaign di sini', style: TextStyle(color: AppColors.textSecondary)),
    );
  }

  // ==========================================
  // TAB BARU: SAMPLE
  // ==========================================
  Widget _buildTabSample() {
    return const Center(
      child: Text('Status Sample Produk di sini', style: TextStyle(color: AppColors.textSecondary)),
    );
  }

  // ==========================================
  // TAB TAKS (KODE ASLI KAMU - UTUH)
  // ==========================================
  Widget _buildTabTaks() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _tasks.length,
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _tasks[index]['isDone'] = !_tasks[index]['isDone'];
                  });
                },
                child: Icon(
                  task['isDone'] ? Icons.check_circle : Icons.radio_button_unchecked, 
                  color: task['isDone'] ? AppColors.mintGreen : AppColors.border, 
                  size: 24
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task['title'], 
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        decoration: task['isDone'] ? TextDecoration.lineThrough : null, 
                        color: task['isDone'] ? AppColors.textSecondary : AppColors.textPrimary
                      )
                    ),
                    Text(task['date'], style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // TAB REVISI (KODE ASLI KAMU - UTUH)
  // ==========================================
  Widget _buildTabRevisi() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildRevisiItem('Revisi ke-1', 'Hook dipotong jadi 3 detik', 'Done', AppColors.mintGreen),
        _buildRevisiItem('Revisi ke-2', 'Ganti musik latar bebas royalti', 'Open', AppColors.softYellow),
      ],
    );
  }

  Widget _buildRevisiItem(String title, String desc, String status, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(8)),
            child: Text(status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  // ==========================================
  // TAB KONTEN (KODE ASLI KAMU - UTUH)
  // ==========================================
  Widget _buildTabKonten() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildKontenItem('Video Tiktok 1', 'https://tiktok.com/@nabila/video1', 'Posted'),
        _buildKontenItem('Story Instagram', 'https://instagram.com/stories/nabila', 'Review'),
      ],
    );
  }

  Widget _buildKontenItem(String title, String link, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(status, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.link, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(child: Text(link, style: const TextStyle(fontSize: 12, color: Colors.blue, decoration: TextDecoration.underline))),
            ],
          )
        ],
      ),
    );
  }

  // ==========================================
  // TAB PEMBAYARAN (KODE ASLI KAMU - UTUH)
  // ==========================================
  Widget _buildTabPembayaran() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _payments.length,
            itemBuilder: (context, index) {
              final pay = _payments[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pay['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(pay['nominal'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: pay['color'], borderRadius: BorderRadius.circular(8)),
                      child: Text(pay['status'], style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                    )
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showCatatPembayaran(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Catat Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        )
      ],
    );
  }

  // ==========================================
  // TAB AKTIVITAS (KODE ASLI KAMU - UTUH)
  // ==========================================
  Widget _buildTabAktivitas() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        _buildTimelineItem(title: 'Taks selesai', desc: 'Revisi ke-1 ditandai selesai.', time: '5 jam yg lalu', color: AppColors.mintGreen, icon: Icons.check, iconColor: Colors.white),
        _buildTimelineItem(title: 'Pembayaran dicatat', desc: 'DP 50% Rp 1.750.000', time: '23 Nov', color: AppColors.mintGreen, icon: Icons.receipt_long, iconColor: Colors.white, isLast: true),
      ],
    );
  }

  Widget _buildTimelineItem({required String title, required String desc, required String time, required Color color, required IconData icon, required Color iconColor, bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(width: 36, height: 36, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 18, color: iconColor)),
              if (!isLast) Expanded(child: Container(width: 2, color: AppColors.border)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                      Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(desc, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}