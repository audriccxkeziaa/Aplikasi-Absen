/// Konfigurasi global aplikasi.
///
/// Cukup ubah nilai di file ini untuk menyesuaikan aplikasi tanpa
/// mengutak-atik kode lain.
class AppConfig {
  AppConfig._();

  /// Nama aplikasi yang tampil di judul.
  static const String appName = 'Absen Warung';

  /// Nama warung milik om (tampil di layar absen).
  static const String namaTempat = 'Warung Om';

  /// PIN untuk membuka MODE ADMIN (pantau) dan untuk mengubah mode HP.
  ///
  /// Tujuannya: hanya om yang bisa masuk ke mode Admin (lihat rekap & kelola
  /// karyawan) dan hanya om yang bisa mengubah peran HP. Karyawan di HP warung
  /// hanya bisa absen.
  ///
  /// >>> WAJIB GANTI sebelum dibagikan! <<< Jangan biarkan angka contoh di
  /// bawah — pilih PIN rahasia milik om sendiri (hindari yang gampang ditebak
  /// seperti 1234 / 0000 / tanggal lahir). Karyawan jangan sampai tahu PIN ini.
  /// - Ganti angkanya sesuai keinginan om.
  /// - Kosongkan ('') untuk MEMATIKAN kunci PIN (tidak disarankan).
  ///
  /// CATATAN: PIN ini hanya gerbang LOKAL dan hanya dipakai di mode LOKAL
  /// (useFirebase = false). Di mode Firebase, akses Admin dijaga oleh LOGIN
  /// ADMIN sungguhan (email + password, lihat [adminEmail]) yang dipaksa server.
  static const String adminPin = '7391';

  /// Email akun ADMIN (om) untuk login di HP Admin saat mode Firebase.
  ///
  /// Server Firebase HANYA mengizinkan email ini untuk: mengubah daftar
  /// karyawan & menghapus catatan absen. Karyawan (anonim) tidak bisa.
  ///
  /// >>> Nilai ini HARUS SAMA PERSIS dengan email di firebase/firestore.rules
  /// (fungsi isAdmin). <<< Buat akunnya dulu di Firebase Console > Authentication
  /// (provider Email/Password), lalu pakai email + password itu untuk login.
  /// Boleh diganti ke email asli om (mis. Gmail) supaya bisa reset password —
  /// asalkan diganti juga di firestore.rules lalu deploy ulang.
  static const String adminEmail = 'guestacczxz@gmail.com';

  /// Saklar utama sumber data.
  ///
  /// - `false` => MODE LOKAL. Data disimpan di HP itu saja (shared_preferences),
  ///   tanpa internet. Berguna untuk MENCOBA aplikasi di 1 HP. TAPI HP admin
  ///   TIDAK akan bisa melihat data HP warung (beda HP = beda data). INI DEFAULT.
  ///
  /// - `true`  => MODE FIREBASE. Semua absen dikirim ke 1 database online,
  ///   sehingga HP admin (om) bisa memantau data HP warung dari mana saja
  ///   (beda kota sekalipun). >>> WAJIB pakai ini untuk pemakaian sebenarnya. <<<
  ///   Selesaikan dulu setup Firebase (lihat SETUP.md) sebelum diubah ke `true`,
  ///   kalau tidak aplikasi gagal jalan.
  static const bool useFirebase = true;

  /// Jam kerja standar (untuk penanda "terlambat"). 24 jam.
  /// Contoh: masuk seharusnya jam 08:00.
  static const int jamMasukStandar = 8;
  static const int menitMasukStandar = 0;

  /// Toleransi keterlambatan dalam menit sebelum dihitung "terlambat".
  static const int toleransiTerlambatMenit = 5;
}
