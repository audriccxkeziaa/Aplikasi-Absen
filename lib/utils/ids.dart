import 'dart:math';

final _rng = Random();

/// Membuat ID unik sederhana (waktu + acak). Cukup untuk kebutuhan
/// 10 orang. Contoh: "1717759200000-4821".
String buatId() {
  final ms = DateTime.now().millisecondsSinceEpoch;
  final acak = _rng.nextInt(9000) + 1000;
  return '$ms-$acak';
}
