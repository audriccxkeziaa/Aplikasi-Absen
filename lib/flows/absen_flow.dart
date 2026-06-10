import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/repository_provider.dart';
import '../models/attendance_record.dart';
import '../models/employee.dart';
import '../services/photo_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/ids.dart';

/// Alur lengkap 1x absen: ambil FOTO bukti (wajib) -> simpan -> tampilkan hasil.
///
/// Keamanan: identitas dipilih dari daftar nama, lalu DIBUKTIKAN dengan foto
/// yang dijepret langsung di tempat (tidak bisa ambil dari galeri). Admin bisa
/// mencocokkan wajah di foto dengan nama yang dipilih, sehingga titip absen
/// gampang ketahuan. Waktu absen memakai jam server (lihat AttendanceRecord),
/// jadi mengubah jam HP tidak mengubah waktu resmi.
///
/// Mengembalikan `true` bila absen berhasil dicatat.
Future<bool> jalankanAbsen(
  BuildContext context, {
  required Employee employee,
  required AttendanceType type,
}) async {
  // 1) Foto bukti — WAJIB. Kamera langsung, tanpa galeri.
  final foto = await PhotoService().ambilSelfieAbsen();
  if (!context.mounted) return false;
  if (!foto.ada) {
    _snack(context, foto.pesan ?? 'Foto wajib untuk absen.', sukses: false);
    return false;
  }

  // 2) Simpan catatan absen (waktu jam HP; di Firebase ditimpa jam server).
  final record = AttendanceRecord(
    id: buatId(),
    employeeId: employee.id,
    employeeNama: employee.nama,
    type: type,
    waktu: DateTime.now(),
    fotoBase64: foto.base64,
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
          if (r.adaFoto) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                base64Decode(r.fotoBase64!),
                width: 96,
                height: 96,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
          ],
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
