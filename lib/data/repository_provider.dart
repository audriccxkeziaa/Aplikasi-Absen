import '../config.dart';
import 'attendance_repository.dart';
import 'local_repository.dart';

// ============================================================================
//  Pemilih sumber data aktif (LOKAL vs FIREBASE).
//
//  Default: LOKAL (LocalRepository) — langsung jalan tanpa setup.
//
//  Untuk pindah ke Firebase (setelah selesai SETUP.md):
//    1) Salin file  firebase/firebase_repository.dart  ke  lib/data/
//    2) Buka komentar 2 baris bertanda  // FIREBASE:  di bawah.
//    3) Set  AppConfig.useFirebase = true  di lib/config.dart
// ============================================================================

import 'firebase_repository.dart';

class Repo {
  Repo._();

  static AttendanceRepository? _instance;

  /// Akses repository aktif (sudah di-init di main.dart).
  static AttendanceRepository get instance {
    final repo = _instance;
    if (repo == null) {
      throw StateError('Repo belum di-init. Panggil Repo.init() di main().');
    }
    return repo;
  }

  /// Dipanggil sekali di main() sebelum runApp.
  static Future<void> init() async {
    if (AppConfig.useFirebase) {
      _instance = FirebaseRepository();
    } else {
      _instance = LocalRepository();
    }
    await _instance!.init();
  }
}
