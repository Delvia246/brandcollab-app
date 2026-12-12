import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_colors.dart';

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  // --- FUNGSI MENGAMBIL DATA DARI DATABASE ---
  Future<void> _fetchNotifications() async {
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
        List<Map<String, dynamic>> fetchedNotifs = [];

        for (var deal in deals) {
          String status = deal['status']?.toString() ?? 'Berjalan';
          String isArchived = deal['is_archived']?.toString() ?? '0';
          
          // Jika deal sudah selesai atau diarsipkan, jangan buat notif
          if (status == 'Selesai' || isArchived == '1') continue;

          // --- LOGIKA OTOMATIS 1: JIKA ADA REVISI ---
          if (status == 'Revisi') {
            fetchedNotifs.add({
              'icon': Icons.edit_note,
              'iconColor': AppColors.primary,
              'title': 'Revisi ${deal['brand_name']}',
              'desc': 'Brand meminta revisi untuk campaign ${deal['campaign_name']}. Segera cek!',
              'time': 'Butuh tindakan',
              'isUnread': true,
            });
          }

          // --- LOGIKA OTOMATIS 2: JIKA ADA DEADLINE ---
          String deadline = deal['deadline']?.toString() ?? '-';
          if (deadline != '-' && deadline.isNotEmpty) {
            fetchedNotifs.add({
              'icon': Icons.access_time_filled,
              'iconColor': AppColors.softYellow,
              'title': 'Deadline ${deal['brand_name']}',
              'desc': 'Segera selesaikan: ${deal['campaign_name']}',
              'time': deadline, // Menampilkan tanggal deadline
              'isUnread': true,
            });
          }
        }

        // Tambahkan beberapa notifikasi sistem (dummy) sebagai pemanis
        fetchedNotifs.add({
          'icon': Icons.inventory,
          'iconColor': AppColors.mintGreen,
          'title': 'Sistem BrandCollab',
          'desc': 'Selamat datang! Pastikan profilmu sudah lengkap.',
          'time': '1 hari lalu',
          'isUnread': false,
        });

        setState(() {
          _notifications = fetchedNotifs;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("Error fetch notifikasi: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Notifikasi', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                for (var notif in _notifications) {
                  notif['isUnread'] = false;
                }
              });
            },
            child: const Text('Tandai semua dibaca', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _notifications.isEmpty
          ? const Center(child: Text('Belum ada notifikasi baru.', style: TextStyle(color: AppColors.textSecondary)))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notif = _notifications[index];
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _notifications[index]['isUnread'] = false;
                    });
                  },
                  child: _buildNotifItem(
                    icon: notif['icon'],
                    iconColor: notif['iconColor'],
                    title: notif['title'],
                    desc: notif['desc'],
                    time: notif['time'],
                    isUnread: notif['isUnread'],
                  ),
                );
              },
            ),
    );
  }

  // Desain UI aslimu tidak diubah sama sekali
  Widget _buildNotifItem({required IconData icon, required Color iconColor, required String title, required String desc, required String time, required bool isUnread}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? Colors.white : Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary))),
                    Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
              ],
            ),
          ),
          
          if (isUnread) ...[
            const SizedBox(width: 8),
            Container(
              width: 8, height: 8,
              decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            )
          ]
        ],
      ),
    );
  }
}