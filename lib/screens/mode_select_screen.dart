import 'package:flutter/material.dart';

import '../config.dart';
import '../services/auth_service.dart';
import '../services/device_settings.dart';
import '../theme.dart';
import '../widgets/pin_dialog.dart';
import 'admin_login_screen.dart';

/// Layar pertama (sekali per HP): tentukan HP ini untuk Absen (warung) atau
/// Pantau (admin). Memilih Admin butuh PIN.
class ModeSelectScreen extends StatelessWidget {
  final VoidCallback onSelesai;
  const ModeSelectScreen({super.key, required this.onSelesai});

  Future<void> _pilihWarung(BuildContext context) async {
    // HP warung pakai login ANONIM: cukup untuk absen, tapi tak bisa mengubah
    // karyawan / menghapus catatan. Pastikan keluar dari akun admin bila ada.
    if (AppConfig.useFirebase) {
      await AuthService.instance.keluarKeAnon();
    }
    final s = await DeviceSettings.load();
    await s.setMode(DeviceMode.warung);
    onSelesai();
  }

  Future<void> _pilihAdmin(BuildContext context) async {
    // Mode Firebase: gerbang = LOGIN ADMIN sungguhan (dipaksa server).
    // Mode lokal (demo 1 HP): gerbang = PIN lokal.
    bool boleh;
    if (AppConfig.useFirebase) {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
      );
      boleh = ok ?? false;
    } else {
      boleh = await mintaPin(
        context,
        judul: 'Mode Admin',
        pesan: 'Masukkan PIN admin untuk mengaktifkan mode pantau.',
      );
    }
    if (!boleh || !context.mounted) return;
    final s = await DeviceSettings.load();
    await s.setMode(DeviceMode.admin);
    onSelesai();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.fingerprint, size: 72, color: AppTheme.primary),
              const SizedBox(height: 12),
              Text(
                AppConfig.appName,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'HP ini akan dipakai sebagai:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 28),
              _KartuMode(
                ikon: Icons.storefront,
                judul: 'HP Absen Warung',
                deskripsi:
                    'Ditaruh di warung sebagai pengganti mesin absen. '
                    'Karyawan ketuk namanya lalu foto langsung sebagai bukti.',
                onTap: () => _pilihWarung(context),
              ),
              const SizedBox(height: 14),
              _KartuMode(
                ikon: Icons.insights,
                judul: 'HP Admin (Pantau)',
                deskripsi:
                    'HP pribadi om untuk memantau rekap & kelola karyawan '
                    'dari mana saja. Perlu login admin.',
                onTap: () => _pilihAdmin(context),
              ),
              const Spacer(),
              const Text(
                'Pilihan bisa diubah lagi nanti (perlu login admin).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuMode extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String deskripsi;
  final VoidCallback onTap;

  const _KartuMode({
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                child: Icon(ikon, color: AppTheme.primary, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      deskripsi,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}
