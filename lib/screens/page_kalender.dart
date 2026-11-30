import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // IMPORT BARU
import 'dart:convert'; // IMPORT BARU
import 'package:shared_preferences/shared_preferences.dart'; // IMPORT BARU
import '../utils/app_colors.dart';

class PageKalender extends StatefulWidget {
  const PageKalender({super.key});

  @override
  State<PageKalender> createState() => _PageKalenderState();
}

class _PageKalenderState extends State<PageKalender> {
  // State untuk menyimpan tanggal yang dipilih
  DateTime _selectedDate = DateTime.now();
  DateTime _currentMonth = DateTime.now();

  // --- STATE BARU UNTUK DATA DATABASE ---
  bool _isLoading = true;
  List<Map<String, dynamic>> _events = []; 

  @override
  void initState() {
    super.initState();
    _fetchCalendarData(); // Panggil data dari API
  }

  // --- FUNGSI MENGAMBIL DATA DARI DATABASE ---
  Future<void> _fetchCalendarData() async {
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
        List<Map<String, dynamic>> fetchedEvents = [];

        for (var deal in deals) {
          // Abaikan yang diarsipkan
          if (deal['is_archived'].toString() == '1') continue;

          // Gunakan "Fungsi Ajaib" untuk membaca teks deadline menjadi tanggal
          DateTime? parsedDate = _parseDeadlineToDate(deal['deadline']?.toString() ?? '');

          // Jika tanggal berhasil dibaca, masukkan ke list
          if (parsedDate != null) {
            fetchedEvents.add({
              'date': parsedDate,
              'title': '${deal['campaign_name']} (${deal['brand_name']})',
              'time': '18.00', // Dummy time karena DB belum ada jam
              'type': 'Deadline',
              'color': deal['status'] == 'Selesai' ? AppColors.mintGreen : AppColors.primary,
              'brand': deal['brand_name']
            });
          }
        }

        setState(() {
          _events = fetchedEvents;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print("Error fetch calendar: $e");
    }
  }

  // --- FUNGSI AJAIB: MENGUBAH TEKS MENJADI TANGGAL ---
  DateTime? _parseDeadlineToDate(String text) {
    if (text.isEmpty || text.toLowerCase().contains('tanpa')) return null;

    // Cari pola seperti "20 Nov" atau "4 Des"
    RegExp regExp = RegExp(r'(\d+)\s*(Jan|Feb|Mar|Apr|Mei|Jun|Jul|Agu|Sep|Okt|Nov|Des)', caseSensitive: false);
    var match = regExp.firstMatch(text);

    if (match != null) {
      int day = int.parse(match.group(1)!);
      String monthStr = match.group(2)!.toLowerCase();
      
      Map<String, int> months = {
        'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'mei': 5, 'jun': 6,
        'jul': 7, 'agu': 8, 'sep': 9, 'okt': 10, 'nov': 11, 'des': 12
      };
      
      int month = months[monthStr] ?? DateTime.now().month;
      
      // Asumsi tahun berjalan
      return DateTime(DateTime.now().year, month, day);
    }
    return null; // Jika format tidak dikenali
  }

  // Fungsi untuk mengecek apakah suatu tanggal punya event
  bool _hasEvent(DateTime date) {
    return _events.any((event) => 
      event['date'].day == date.day && 
      event['date'].month == date.month && 
      event['date'].year == date.year
    );
  }

  // Fungsi untuk mendapatkan warna dot event pertama di tanggal tersebut
  Color? _getEventColor(DateTime date) {
    try {
      final event = _events.firstWhere((event) => 
        event['date'].day == date.day && 
        event['date'].month == date.month && 
        event['date'].year == date.year
      );
      return event['color'];
    } catch (e) {
      return null;
    }
  }

  // Mendapatkan jumlah hari dalam bulan ini
  int _getDaysInMonth(DateTime month) {
    return DateTime(month.year, month.month + 1, 0).day;
  }

  // Mendapatkan hari pertama dalam bulan (1 = Senin, 7 = Minggu)
  int _getFirstWeekday(DateTime month) {
    int weekday = DateTime(month.year, month.month, 1).weekday;
    return weekday; 
  }

  // List nama bulan
  final List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  Widget build(BuildContext context) {
    // Filter event berdasarkan tanggal yang dipilih
    final selectedEvents = _events.where((event) => 
      event['date'].day == _selectedDate.day && 
      event['date'].month == _selectedDate.month && 
      event['date'].year == _selectedDate.year
    ).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Kalender', 
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        actions: [
          // TOMBOL REFRESH TAMBAHAN
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: _fetchCalendarData,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 120), // Spasi bawah untuk navbar
        child: Column(
          children: [
            // --- HEADER BULAN & TAHUN ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, size: 18, color: AppColors.textSecondary),
                  onPressed: () {
                    setState(() {
                      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                    });
                  },
                ),
                Text(
                  '${_months[_currentMonth.month - 1]} ${_currentMonth.year}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, size: 18, color: AppColors.textSecondary),
                  onPressed: () {
                    setState(() {
                      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),

            // --- HARI DALAM SEMINGGU ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text('Sen', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('Sel', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('Rab', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('Kam', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('Jum', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('Sab', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('Min', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),

            // --- GRID KALENDER ---
            _buildCalendarGrid(),
            
            const SizedBox(height: 24),

            // --- LEGEND WARNA ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend(AppColors.primary, 'Deadline'),
                const SizedBox(width: 16),
                _buildLegend(AppColors.softYellow, 'Posting'),
                const SizedBox(width: 16),
                _buildLegend(AppColors.mintGreen, 'Selesai'),
              ],
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            // --- JADWAL HARI INI ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jadwal (${_selectedDate.day} ${_months[_selectedDate.month - 1]})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                Text('${selectedEvents.length} Tugas', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),

            // --- LIST JADWAL / LOADING ---
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (selectedEvents.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(Icons.event_available, size: 50, color: AppColors.border),
                      const SizedBox(height: 12),
                      const Text('Tidak ada jadwal di tanggal ini.', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              )
            else
              ...selectedEvents.map((event) => _buildEventCard(event)),
          ],
        ),
      ),
    );
  }

  // --- WIDGET GRID KALENDER ---
  Widget _buildCalendarGrid() {
    int daysInMonth = _getDaysInMonth(_currentMonth);
    int firstWeekday = _getFirstWeekday(_currentMonth);
    
    int emptyCells = firstWeekday - 1; 

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: daysInMonth + emptyCells,
      itemBuilder: (context, index) {
        if (index < emptyCells) {
          return const SizedBox(); 
        }
        
        int day = index - emptyCells + 1;
        DateTime date = DateTime(_currentMonth.year, _currentMonth.month, day);
        bool isSelected = _selectedDate.day == day && _selectedDate.month == _currentMonth.month && _selectedDate.year == _currentMonth.year;
        bool hasEvent = _hasEvent(date);
        Color? eventColor = _getEventColor(date);

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = date; 
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
                if (hasEvent && !isSelected)
                  Positioned(
                    bottom: 6,
                    child: Container(
                      width: 4, height: 4,
                      decoration: BoxDecoration(color: eventColor, shape: BoxShape.circle),
                    ),
                  )
              ],
            ),
          ),
        );
      },
    );
  }

  // --- WIDGET LEGEND ---
  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  // --- WIDGET KARTU JADWAL ---
  Widget _buildEventCard(Map<String, dynamic> event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 50,
            decoration: BoxDecoration(
              color: event['color'],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event['title'],
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text('${event['time']} • ${event['brand']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                )
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: event['color'].withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              event['type'],
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
          )
        ],
      ),
    );
  }
}