import 'package:flutter/material.dart';

import '../data/repository_provider.dart';
import '../models/attendance_record.dart';
import '../models/employee.dart';
import '../services/biometric_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/ids.dart';

/// Alur lengkap 1x absen: verifikasi sidik jari -> simpan -> tampilkan hasil.
///
/// Dipakai oleh layar Warung (HP bersama) maupun Sales (HP pribadi).
/// Mengembalikan `true` bila absen berhasil dicatat.
Future<bool> jalankanAbsen(
  BuildContext context, {
  required Employee employee,
  required AttendanceType type,
}) async {
  final bio = BiometricService();
  final adaBiometrik = await bio.tersedia();
  if (!context.mounted) return false;

  // 1) Verifikasi.
  if (adaBiometrik) {
    final hasil = await bio.verifikasi(
      alasan: 'Tempelkan sidik jari untuk absen ${type.label} '
          'atas nama ${employee.nama}',
      izinkanPin: true,
    );
    if (!context.mounted) return false;
    if (!hasil.sukses) {
      _snack(context, hasil.pesan ?? 'Verifikasi gagal.', sukses: false);
      return false;
    }
  } else {
    // HP tidak punya sidik jari aktif -> minta konfirmasi manual agar tetap bisa.
    final lanjut = await _konfirmasiTanpaBiometrik(context, employee, type);
    if (lanjut != true) return false;
  }

  // 2) Simpan catatan absen.
  final record = AttendanceRecord(
    id: buatId(),
    employeeId: employee.id,
    employeeNama: employee.nama,
    type: type,
    waktu: DateTime.now(),
  );
  await Repo.instance.catatAbsen(record);
  if (!context.mounted) return false;

  // 3) Tampilkan hasil.
  await _dialogBerhasil(context, record);
  return true;
}

void _snack(BuildContext context, String pesan, {required bool sukses}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(pesan),
      backgroundColor: sukses ? AppTheme.masuk : AppTheme.pulang,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

Future<bool?> _konfirmasiTanpaBiometrik(
  BuildContext context,
  Employee employee,
  AttendanceType type,
) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Sidik jari belum aktif'),
      content: Text(
        'HP ini belum punya sidik jari yang terdaftar.\n\n'
        'Lanjutkan absen ${type.label} untuk ${employee.nama} tanpa sidik jari?\n\n'
        'Saran: aktifkan sidik jari di Pengaturan HP agar lebih aman.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Lanjut'),
        ),
      ],
    ),
  );
}

Future<void> _dialogBerhasil(BuildContext context, AttendanceRecord r) {
  final masuk = r.type == AttendanceType.masuk;
  final warna = masuk ? AppTheme.masuk : AppTheme.pulang;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        masuk ? Icons.check_circle : Icons.logout,
        color: warna,
        size: 56,
      ),
      title: Text('Absen ${r.type.label} Berhasil'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            r.employeeNama,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            Fmt.jamDetik(r.waktu),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          Text(Fmt.tanggalPanjang(r.waktu)),
          if (masuk && Fmt.terlambat(r.waktu)) ...[
            const SizedBox(height: 8),
            const Text(
              'Terlambat',
              style: TextStyle(
                color: AppTheme.terlambat,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Selesai'),
        ),
      ],
    ),
  );
}
