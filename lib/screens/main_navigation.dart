import 'package:flutter/material.dart';
import 'dart:ui';
import '../utils/app_colors.dart';
import 'page_hari_ini.dart';
import 'page_kerja_sama.dart';
import 'page_kalender.dart';
import 'page_pembayaran.dart';
import 'page_profil.dart';

class MainNavigation extends StatefulWidget {
  final String namaUser;
  final String usernameUser;

  const MainNavigation({
    super.key, 
    required this.namaUser, 
    required this.usernameUser
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // --- TAMBAHAN BARU: Kunci untuk memanggil refresh di halaman pembayaran ---
  final GlobalKey<PagePembayaranState> _paymentKey = GlobalKey<PagePembayaranState>();

  late final List<Widget> _pages = [
    PageHariIni(namaUser: widget.namaUser),
    
    const PageKerjaSama(),
    const PageKalender(),
    // --- TAMBAHAN BARU: Memasang kunci di sini ---
    PagePembayaran(key: _paymentKey), 
    
    PageProfil(
      namaUser: widget.namaUser, 
      usernameUser: widget.usernameUser
    ),
  ];

  final List<Map<String, dynamic>> _navItems = [
    {'icon': Icons.today_outlined, 'activeIcon': Icons.today, 'label': 'Hari Ini'},
    {'icon': Icons.handshake_outlined, 'activeIcon': Icons.handshake, 'label': 'Kerja Sama'},
    {'icon': Icons.calendar_month_outlined, 'activeIcon': Icons.calendar_month, 'label': 'Kalender'},
    {'icon': Icons.receipt_long_outlined, 'activeIcon': Icons.receipt_long, 'label': 'Pembayaran'},
    {'icon': Icons.person_outline, 'activeIcon': Icons.person, 'label': 'Profil'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, 
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), 
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(_navItems.length, (index) {
                  final isActive = _selectedIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      
                      // --- TAMBAHAN BARU: Paksa refresh jika yang diklik Pembayaran (index 3) ---
                      if (index == 3) {
                        _paymentKey.currentState?.refreshData();
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.symmetric(horizontal: isActive ? 12 : 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.primaryLight : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isActive ? _navItems[index]['activeIcon'] : _navItems[index]['icon'],
                            color: isActive ? AppColors.primary : AppColors.textSecondary,
                            size: 22,
                          ),
                          if (isActive) ...[
                            const SizedBox(width: 6),
                            Text(
                              _navItems[index]['label'],
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                            )
                          ]
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}