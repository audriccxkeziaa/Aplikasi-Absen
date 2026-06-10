import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/attendance_repository.dart';
import '../data/repository_provider.dart';
import '../models/attendance_record.dart';
import '../models/employee.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/employee_avatar.dart';
import '../widgets/status_chip.dart';
import 'manage_employees_screen.dart';

/// Rangkuman absen 1 karyawan pada tanggal terpilih.
class _Ringkas {
  final Employee employee;
  final TodayStatus status;
  final List<AttendanceRecord> punches;
  _Ringkas(this.employee, this.status, this.punches);
}

/// Beranda HP Admin (om): lihat rekap absen per tanggal (siapa hadir/telat/
/// belum), salin CSV, plus akses Kelola Karyawan & ganti mode HP.
class RekapScreen extends StatefulWidget {
  /// Dipanggil saat om ingin mengubah peran HP ini kembali ke pemilihan mode.
  final VoidCallback onGantiMode;
  const RekapScreen({super.key, required this.onGantiMode});

  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _RekapScreenState extends State<RekapScreen> {
  DateTime _tanggal = DateTime.now();
  List<_Ringkas> _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _loading = true);
    final employees = await Repo.instance.getEmployees();
    final records = await Repo.instance.getRecordsByDate(_tanggal);

    final hasil = <_Ringkas>[];
    for (final e in employees) {
      final punches = records.where((r) => r.employeeId == e.id).toList()
        ..sort((a, b) => a.waktu.compareTo(b.waktu));
      hasil.add(_Ringkas(e, _hitungStatus(punches), punches));
    }
    if (!mounted) return;
    setState(() {
      _data = hasil;
      _loading = false;
    });
  }

  TodayStatus _hitungStatus(List<AttendanceRecord> punches) {
    if (punches.isEmpty) return const TodayStatus();
    DateTime? masuk;
    DateTime? pulang;
    for (final r in punches) {
      if (r.type == AttendanceType.masuk) {
        masuk ??= r.waktu;
      } else {
        pulang = r.waktu;
      }
    }
    return TodayStatus(masuk: masuk, pulang: pulang, lastType: punches.last.type);
  }

  Future<void> _pilihTanggal() async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('id', 'ID'),
    );
    if (pilih != null) {
      setState(() => _tanggal = pilih);
      _muat();
    }
  }

  void _gantiHari(int delta) {
    setState(() => _tanggal = _tanggal.add(Duration(days: delta)));
    _muat();
  }

  Future<void> _salinCsv() async {
    final b = StringBuffer('Tanggal,Nama,Masuk,Pulang,Status\n');
    for (final r in _data) {
      final masuk = r.status.masuk == null ? '' : Fmt.jam(r.status.masuk!);
      final pulang = r.status.pulang == null ? '' : Fmt.jam(r.status.pulang!);
      final stat = r.status.masuk == null
          ? 'Belum absen'
          : (Fmt.terlambat(r.status.masuk!) ? 'Terlambat' : 'Tepat waktu');
      b.writeln('${Fmt.tanggalPendek(_tanggal)},${r.employee.nama},'
          '$masuk,$pulang,$stat');
    }
    await Clipboard.setData(ClipboardData(text: b.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rekap CSV disalin. Tempel ke Excel/WhatsApp.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _kelolaKaryawan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ManageEmployeesScreen()),
    );
    _muat();
  }

  Future<void> _konfirmasiGantiMode() async {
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
    final hadir = _data.where((d) => d.status.sudahMasuk).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pantau Absen'),
        actions: [
          IconButton(
            tooltip: 'Salin CSV',
            onPressed: _data.isEmpty ? null : _salinCsv,
            icon: const Icon(Icons.copy_all),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'kelola':
                  _kelolaKaryawan();
                case 'ganti':
                  _konfirmasiGantiMode();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'kelola',
                child: ListTile(
                  leading: Icon(Icons.group),
                  title: Text('Kelola Karyawan'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'ganti',
                child: ListTile(
                  leading: Icon(Icons.sync_alt),
                  title: Text('Ganti Mode HP'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _bilahTanggal(hadir),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _data.isEmpty
                    ? const Center(child: Text('Belum ada karyawan.'))
                    : RefreshIndicator(
                        onRefresh: _muat,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: _data.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) => _kartu(_data[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _bilahTanggal(int hadir) {
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _gantiHari(-1),
                icon: const Icon(Icons.chevron_left, color: Colors.white),
              ),
              Expanded(
                child: InkWell(
                  onTap: _pilihTanggal,
                  child: Column(
                    children: [
                      Text(
                        Fmt.tanggalPanjang(_tanggal),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'ketuk untuk pilih tanggal',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _gantiHari(1),
                icon: const Icon(Icons.chevron_right, color: Colors.white),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                'Hadir $hadir / ${_data.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu(_Ringkas r) {
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        leading: EmployeeAvatar(employee: r.employee),
        title: Text(
          r.employee.nama,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: StatusChip(status: r.status),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: r.punches.isEmpty
            ? [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tidak ada catatan hari ini.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ]
            : r.punches.map((p) => _barisPunch(p, r.employee.nama)).toList(),
      ),
    );
  }

  /// 1 baris catatan absen di rekap: foto bukti + jenis + jam, plus penanda
  /// bila jam HP saat absen mencurigakan (kemungkinan diubah).
  /// Tahan (long-press) untuk menghapus catatan (koreksi admin).
  Widget _barisPunch(AttendanceRecord p, String nama) {
    final masuk = p.type == AttendanceType.masuk;
    final warna = masuk ? AppTheme.masuk : AppTheme.pulang;
    return InkWell(
      onLongPress: () => _hapusPunch(p, nama),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _fotoThumb(p, nama),
          const SizedBox(width: 10),
          Icon(masuk ? Icons.login : Icons.logout, size: 18, color: warna),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${p.type.label}  •  ${Fmt.jamDetik(p.waktu)}'),
                if (p.jamHpMencurigakan)
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 14, color: AppTheme.terlambat),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Jam HP beda jauh dari server '
                          '(HP: ${Fmt.jamDetik(p.waktuHp!)}) — cek manipulasi',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.terlambat),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }

  /// Hapus 1 catatan absen (mis. salah/bogus). Hanya admin yang diizinkan
  /// server. Minta konfirmasi dulu karena tidak bisa dibatalkan.
  Future<void> _hapusPunch(AttendanceRecord p, String nama) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan absen?'),
        content: Text(
          '$nama — ${p.type.label} ${Fmt.jamDetik(p.waktu)}\n\n'
          'Catatan ini akan dihapus permanen. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.pulang),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await Repo.instance.hapusAbsen(p.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan absen dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $e'),
          backgroundColor: AppTheme.pulang,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Thumbnail foto bukti; ketuk untuk memperbesar. Kotak abu bila tak ada foto.
  Widget _fotoThumb(AttendanceRecord p, String nama) {
    if (!p.adaFoto) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.no_photography, size: 18, color: Colors.black38),
      );
    }
    final bytes = base64Decode(p.fotoBase64!);
    return InkWell(
      onTap: () => _lihatFoto(bytes, nama, p),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(bytes, width: 40, height: 40, fit: BoxFit.cover),
      ),
    );
  }

  Future<void> _lihatFoto(Uint8List bytes, String nama, AttendanceRecord p) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '$nama — ${p.type.label} ${Fmt.jamDetik(p.waktu)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Image.memory(bytes, fit: BoxFit.contain),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }
}
