import 'package:intl/intl.dart';

import '../config.dart';

/// Kumpulan format tanggal & jam dalam Bahasa Indonesia.
/// (Locale 'id' diinisialisasi di main.dart.)
class Fmt {
  Fmt._();

  static final _jam = DateFormat('HH:mm', 'id');
  static final _jamDetik = DateFormat('HH:mm:ss', 'id');
  static final _tanggal = DateFormat('EEEE, d MMMM yyyy', 'id');
  static final _tanggalPendek = DateFormat('d MMM yyyy', 'id');

  /// "08:05"
  static String jam(DateTime d) => _jam.format(d);

  /// "08:05:23"
  static String jamDetik(DateTime d) => _jamDetik.format(d);

  /// "Senin, 7 Juni 2026"
  static String tanggalPanjang(DateTime d) => _tanggal.format(d);

  /// "7 Jun 2026"
  static String tanggalPendek(DateTime d) => _tanggalPendek.format(d);

  /// Apakah waktu masuk ini terhitung terlambat (lewat jam standar + toleransi)?
  static bool terlambat(DateTime masuk) {
    final batas = DateTime(
      masuk.year,
      masuk.month,
      masuk.day,
      AppConfig.jamMasukStandar,
      AppConfig.menitMasukStandar + AppConfig.toleransiTerlambatMenit,
    );
    return masuk.isAfter(batas);
  }
}
