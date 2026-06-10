/// Jenis absen: masuk (clock-in) atau pulang (clock-out).
enum AttendanceType {
  masuk,
  pulang;

  String get label => this == AttendanceType.masuk ? 'Masuk' : 'Pulang';

  static AttendanceType fromString(String value) =>
      value == 'pulang' ? AttendanceType.pulang : AttendanceType.masuk;
}

/// 1 catatan absen (1 baris kejadian: si A masuk jam sekian).
class AttendanceRecord {
  final String id;
  final String employeeId;
  final String employeeNama;
  final AttendanceType type;
  final DateTime waktu;

  /// Catatan opsional (mis. alasan terlambat). Boleh kosong.
  final String? catatan;

  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.employeeNama,
    required this.type,
    required this.waktu,
    this.catatan,
  });

  /// Kunci tanggal "yyyy-MM-dd" untuk mengelompokkan & query per hari.
  String get tanggalKey =>
      '${waktu.year.toString().padLeft(4, '0')}-'
      '${waktu.month.toString().padLeft(2, '0')}-'
      '${waktu.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() => {
        'id': id,
        'employeeId': employeeId,
        'employeeNama': employeeNama,
        'type': type.name,
        // Simpan sebagai milidetik epoch agar mudah & aman lintas zona waktu.
        'waktuMs': waktu.millisecondsSinceEpoch,
        'tanggalKey': tanggalKey,
        'catatan': catatan,
      };

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) => AttendanceRecord(
        id: map['id'] as String,
        employeeId: map['employeeId'] as String,
        employeeNama: map['employeeNama'] as String,
        type: AttendanceType.fromString(map['type'] as String? ?? 'masuk'),
        waktu: DateTime.fromMillisecondsSinceEpoch(map['waktuMs'] as int),
        catatan: map['catatan'] as String?,
      );
}
