import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Hasil pengambilan foto bukti absen.
class PhotoResult {
  /// Foto terkompres dalam bentuk base64 (siap simpan ke Firestore/lokal).
  final String? base64;

  /// Pesan bila gagal/dibatalkan (untuk ditampilkan ke pengguna).
  final String? pesan;

  const PhotoResult.sukses(this.base64) : pesan = null;
  const PhotoResult.gagal(this.pesan) : base64 = null;

  bool get ada => base64 != null;
}

/// Mengambil foto WAJIB saat absen.
///
/// PENTING KEAMANAN: sumber dikunci ke [ImageSource.camera] sehingga foto
/// HARUS dijepret langsung di tempat. Tidak ada opsi galeri/berkas, jadi
/// karyawan tidak bisa memilih foto lama / foto orang lain dari penyimpanan.
/// Foto juga langsung diperkecil & dikompres supaya muat disimpan apa adanya
/// di dalam 1 dokumen (tanpa perlu Firebase Storage berbayar).
class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<PhotoResult> ambilSelfieAbsen() async {
    try {
      final XFile? file = await _picker.pickImage(
        // Kunci: hanya kamera, tidak pernah galeri.
        source: ImageSource.camera,
        // Utamakan kamera depan supaya wajah orang yang absen yang terjepret.
        preferredCameraDevice: CameraDevice.front,
        // Perkecil & kompres: ±300-700 px, kualitas rendah => puluhan KB saja.
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 45,
        // Tak perlu metadata (lokasi dll) -> hindari minta izin tambahan.
        requestFullMetadata: false,
      );
      if (file == null) {
        return const PhotoResult.gagal('Absen dibatalkan — foto wajib diambil.');
      }
      final bytes = await file.readAsBytes();
      return PhotoResult.sukses(base64Encode(bytes));
    } catch (e) {
      return PhotoResult.gagal('Gagal mengambil foto: $e');
    }
  }
}
