/// Jenis absen: masuk (clock-in) atau pulang (clock-out).
enum AttendanceType {
  masuk,
  pulang;

  String get label => this == AttendanceType.masuk ? 'Masuk' : 'Pulang';

  static AttendanceType fromString(String value) =>
      value == 'pulang' ? AttendanceType.pulang : AttendanceType.masuk;
}

/// Selisih (menit) antara jam HP dan jam server yang dianggap mencurigakan.
/// Di atas ini, kemungkinan jam HP sengaja diubah untuk mengakali waktu absen.
const int _ambangJamMencurigakanMenit = 3;

/// 1 catatan absen (1 baris kejadian: si A masuk jam sekian).
class AttendanceRecord {
  final String id;
  final String employeeId;
  final String employeeNama;
  final AttendanceType type;

  /// Waktu RESMI absen.
  ///
  /// Di mode Firebase ini berasal dari **jam server** (tak bisa diakali dengan
  /// mengubah jam HP). Di mode lokal ini sama dengan jam HP.
  final DateTime waktu;

  /// Waktu menurut **jam HP** saat absen (hanya terisi di mode Firebase, untuk
  /// dibandingkan dengan [waktu]/jam server). null bila tidak relevan.
  final DateTime? waktuHp;

  /// Foto bukti absen (base64 JPEG terkompres), dijepret langsung saat absen.
  /// Bisa null untuk catatan lama sebelum fitur foto ada.
  final String? fotoBase64;

  /// Catatan opsional (mis. alasan terlambat). Boleh kosong.
  final String? catatan;

  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.employeeNama,
    required this.type,
    required this.waktu,
    this.waktuHp,
    this.fotoBase64,
    this.catatan,
  });

  /// Kunci tanggal "yyyy-MM-dd" untuk mengelompokkan & query per hari.
  String get tanggalKey =>
      '${waktu.year.toString().padLeft(4, '0')}-'
      '${waktu.month.toString().padLeft(2, '0')}-'
      '${waktu.day.toString().padLeft(2, '0')}';

  bool get adaFoto => fotoBase64 != null && fotoBase64!.isNotEmpty;

  /// true bila jam HP saat absen berbeda jauh dari jam server — indikasi
  /// jam HP diubah untuk mengakali waktu absen. Ditampilkan ke admin.
  bool get jamHpMencurigakan {
    final hp = waktuHp;
    if (hp == null) return false;
    return waktu.difference(hp).abs().inMinutes.abs() >=
        _ambangJamMencurigakanMenit;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'employeeId': employeeId,
        'employeeNama': employeeNama,
        'type': type.name,
        // Simpan sebagai milidetik epoch agar mudah & aman lintas zona waktu.
        // Ini waktu menurut JAM HP. Di Firebase, waktu resmi diambil dari
        // field 'waktuServer' (serverTimestamp) yang ditambahkan repo.
        'waktuMs': waktu.millisecondsSinceEpoch,
        'tanggalKey': tanggalKey,
        'fotoBase64': fotoBase64,
        'catatan': catatan,
      };

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    final hpMs = map['waktuMs'] as int;
    // Diisi FirebaseRepository dari serverTimestamp (jam server). Bila ada,
    // inilah waktu resmi, dan waktuMs (jam HP) dipakai sebagai pembanding.
    final serverMs = map['waktuServerMs'] as int?;
    return AttendanceRecord(
      id: map['id'] as String,
      employeeId: map['employeeId'] as String,
      employeeNama: map['employeeNama'] as String,
      type: AttendanceType.fromString(map['type'] as String? ?? 'masuk'),
      waktu: DateTime.fromMillisecondsSinceEpoch(serverMs ?? hpMs),
      waktuHp:
          serverMs != null ? DateTime.fromMillisecondsSinceEpoch(hpMs) : null,
      fotoBase64: map['fotoBase64'] as String?,
      catatan: map['catatan'] as String?,
    );
  }
}
