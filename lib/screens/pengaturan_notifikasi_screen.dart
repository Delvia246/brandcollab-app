import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class PengaturanNotifikasiScreen extends StatefulWidget {
  const PengaturanNotifikasiScreen({super.key});

  @override
  State<PengaturanNotifikasiScreen> createState() => _PengaturanNotifikasiScreenState();
}

class _PengaturanNotifikasiScreenState extends State<PengaturanNotifikasiScreen> {
  bool _deadlineNotif = true;
  bool _revisiNotif = true;
  bool _pembayaranNotif = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifikasi', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSwitchItem(
            'Pengingat Deadline',
            'Notifikasi H-1 dan saat deadline tiba.',
            _deadlineNotif,
            (val) => setState(() => _deadlineNotif = val),
          ),
          const Divider(),
          _buildSwitchItem(
            'Update Revisi',
            'Notifikasi saat brand menambahkan revisi baru.',
            _revisiNotif,
            (val) => setState(() => _revisiNotif = val),
          ),
          const Divider(),
          _buildSwitchItem(
            'Status Pembayaran',
            'Notifikasi saat pembayaran dicairkan brand.',
            _pembayaranNotif,
            (val) => setState(() => _pembayaranNotif = val),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchItem(String title, String subtitle, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      value: value,
      activeColor: AppColors.primary,
      onChanged: onChanged,
    );
  }
}