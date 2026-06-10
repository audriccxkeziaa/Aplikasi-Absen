import 'dart:async';

import 'package:flutter/material.dart';

import '../config.dart';
import '../data/attendance_repository.dart';
import '../data/repository_provider.dart';
import '../flows/absen_flow.dart';
import '../models/attendance_record.dart';
import '../models/employee.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/employee_avatar.dart';
import '../widgets/pin_dialog.dart';
import '../widgets/status_chip.dart';
import 'admin_login_screen.dart';

/// HP Absen Warung: pengganti mesin absen. Hanya untuk absen.
/// Semua karyawan tampil sebagai kartu. Ketuk nama -> pilih Masuk/Pulang ->
/// sidik jari -> tercatat. Tidak ada akses rekap/kelola di sini (itu di HP admin).
class HomeScreen extends StatefulWidget {
  /// Dipanggil saat om ingin mengubah peran HP ini (perlu PIN).
  final VoidCallback onGantiMode;
  const HomeScreen({super.key, required this.onGantiMode});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Employee> _karyawan = [];
  final Map<String, TodayStatus> _status = {};
  bool _loading = true;
  Timer? _jamTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _muat();
    _jamTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _jamTimer?.cancel();
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() => _loading = true);
    final list = await Repo.instance.getEmployees();
    _status.clear();
    for (final e in list) {
      _status[e.id] = await Repo.instance.getTodayStatus(e.id);
    }
    if (!mounted) return;
    setState(() {
      _karyawan = list;
      _loading = false;
    });
  }

  Future<void> _ketukKaryawan(Employee e) async {
    final status = _status[e.id] ?? const TodayStatus();
    final aksi = await _pilihAksi(e, status);
    if (aksi == null || !mounted) return;
    final sukses = await jalankanAbsen(context, employee: e, type: aksi);
    if (sukses) _muat();
  }

  Future<AttendanceType?> _pilihAksi(Employee e, TodayStatus status) {
    final saran = status.aksiBerikutnya;
    return showModalBottomSheet<AttendanceType>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmployeeAvatar(employee: e, size: 64),
            const SizedBox(height: 12),
            Text(
              e.nama,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            StatusChip(status: status),
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: saran == AttendanceType.masuk
                    ? AppTheme.masuk
                    : AppTheme.pulang,
              ),
              icon: Icon(
                saran == AttendanceType.masuk ? Icons.login : Icons.logout,
              ),
              label: Text('Absen ${saran.label}'),
              onPressed: () => Navigator.pop(ctx, saran),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(
                ctx,
                saran == AttendanceType.masuk
                    ? AttendanceType.pulang
                    : AttendanceType.masuk,
              ),
              child: Text(
                'Absen ${saran == AttendanceType.masuk ? 'Pulang' : 'Masuk'} (jarang)',
                style: const TextStyle(color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ubah peran HP ini (mis. dari Warung jadi Admin). Dikunci login admin
  /// (mode Firebase) atau PIN (mode lokal) supaya karyawan tak bisa mengubahnya.
  Future<void> _gantiMode() async {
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
        pesan: 'Masukkan PIN admin untuk mengubah peran HP ini.',
      );
    }
    if (!boleh || !mounted) return;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti mode HP?'),
        content: const Text(
          'HP ini akan kembali ke layar pemilihan mode. '
          'Data absen tidak terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ganti'),
          ),
        ],
      ),
    );
    if (yakin == true) widget.onGantiMode();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.namaTempat),
        actions: [
          IconButton(
            onPressed: _gantiMode,
            icon: const Icon(Icons.lock_outline),
            tooltip: 'Pengaturan HP (admin)',
          ),
        ],
      ),
      body: Column(
        children: [
          _HeaderJam(now: _now),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _karyawan.isEmpty
                    ? _kosong()
                    : RefreshIndicator(
                        onRefresh: _muat,
                        child: GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.9,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _karyawan.length,
                          itemBuilder: (_, i) {
                            final e = _karyawan[i];
                            return _KartuKaryawan(
                              employee: e,
                              status: _status[e.id] ?? const TodayStatus(),
                              onTap: () => _ketukKaryawan(e),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _kosong() => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.group_off, size: 56, color: Colors.black26),
              SizedBox(height: 12),
              Text(
                'Belum ada karyawan.\n'
                'Minta om menambahkan dari HP Admin '
                '(Kelola Karyawan).',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      );
}

class _HeaderJam extends StatelessWidget {
  final DateTime now;
  const _HeaderJam({required this.now});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.primary,
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      child: Column(
        children: [
          Text(
            Fmt.jamDetik(now),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          Text(
            Fmt.tanggalPanjang(now),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ketuk nama Anda untuk absen',
            style: TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _KartuKaryawan extends StatelessWidget {
  final Employee employee;
  final TodayStatus status;
  final VoidCallback onTap;

  const _KartuKaryawan({
    required this.employee,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EmployeeAvatar(employee: employee, size: 60),
              const SizedBox(height: 10),
              Text(
                employee.nama,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              StatusChip(status: status),
            ],
          ),
        ),
      ),
    );
  }
}
