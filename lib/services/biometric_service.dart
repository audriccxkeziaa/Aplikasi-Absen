import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

/// Hasil percobaan verifikasi sidik jari.
class BiometricResult {
  final bool sukses;
  final String? pesan;
  const BiometricResult(this.sukses, [this.pesan]);
}

/// Layanan verifikasi sidik jari / biometrik HP.
///
/// PENTING: di HP, fingerprint memverifikasi PEMILIK HP (sidik jari yang
/// terdaftar di HP), bukan mengidentifikasi orang sembarangan. Jadi:
/// - HP pribadi (sales)  -> memastikan "ini benar pemilik HP".
/// - HP bersama (warung) -> hanya jadi konfirmasi tekan; identitas dipilih
///   dari daftar nama dulu.
class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Apakah HP ini mendukung & punya biometrik yang siap dipakai.
  Future<bool> tersedia() async {
    try {
      final didukung = await _auth.isDeviceSupported();
      final bisa = await _auth.canCheckBiometrics;
      return didukung && bisa;
    } on PlatformException {
      return false;
    }
  }

  /// Minta verifikasi sidik jari.
  ///
  /// [izinkanPin]: jika true, saat sidik jari gagal/ tidak ada, HP boleh
  /// minta PIN/pola/sandi layar sebagai gantinya (berguna untuk HP warung
  /// bersama). Jika false, hanya biometrik.
  Future<BiometricResult> verifikasi({
    required String alasan,
    bool izinkanPin = true,
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: alasan,
        options: AuthenticationOptions(
          biometricOnly: !izinkanPin,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'Verifikasi Absen',
            biometricHint: 'Tempelkan sidik jari',
            cancelButton: 'Batal',
            biometricNotRecognized: 'Sidik jari tidak dikenali, coba lagi',
            biometricRequiredTitle: 'Sidik jari belum diatur',
            goToSettingsButton: 'Buka Pengaturan',
            goToSettingsDescription:
                'Atur sidik jari di Pengaturan HP terlebih dahulu.',
          ),
          IOSAuthMessages(
            cancelButton: 'Batal',
            goToSettingsButton: 'Pengaturan',
            goToSettingsDescription: 'Atur Touch ID/Face ID dulu.',
            lockOut: 'Aktifkan kembali biometrik HP Anda.',
          ),
        ],
      );
      return ok
          ? const BiometricResult(true)
          : const BiometricResult(false, 'Verifikasi dibatalkan.');
    } on PlatformException catch (e) {
      return BiometricResult(false, _pesanError(e));
    }
  }

  String _pesanError(PlatformException e) {
    switch (e.code) {
      case 'NotAvailable':
        return 'Biometrik tidak tersedia di HP ini.';
      case 'NotEnrolled':
        return 'Belum ada sidik jari terdaftar. Atur dulu di Pengaturan HP.';
      case 'LockedOut':
      case 'PermanentlyLockedOut':
        return 'Terlalu banyak percobaan. Coba lagi nanti atau pakai PIN.';
      default:
        return e.message ?? 'Gagal verifikasi.';
    }
  }
}
