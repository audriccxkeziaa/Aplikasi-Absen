import '../models/attendance_record.dart';
import '../models/employee.dart';

/// Status absen seseorang pada 1 hari tertentu.
class TodayStatus {
  /// Jam masuk pertama hari ini (untuk ditampilkan).
  final DateTime? masuk;

  /// Jam pulang terakhir hari ini (untuk ditampilkan).
  final DateTime? pulang;

  /// Jenis catatan terakhir hari ini (penentu aksi berikutnya).
  final AttendanceType? lastType;

  const TodayStatus({this.masuk, this.pulang, this.lastType});

  bool get sudahMasuk => masuk != null;
  bool get sudahPulang => pulang != null;

  /// Aksi berikutnya yang masuk akal untuk orang ini, dilihat dari
  /// catatan TERAKHIR (mendukung beberapa shift dalam sehari):
  /// - belum ada catatan / terakhir Pulang -> berikutnya = Masuk.
  /// - terakhir Masuk                       -> berikutnya = Pulang.
  AttendanceType get aksiBerikutnya {
    if (lastType == AttendanceType.masuk) return AttendanceType.pulang;
    return AttendanceType.masuk;
  }
}

/// Kontrak sumber data. Dipakai sama persis oleh mode LOKAL maupun FIREBASE,
/// sehingga layar (UI) tidak peduli data dari mana.
abstract class AttendanceRepository {
  Future<void> init();

  // ---- Karyawan ----
  Future<List<Employee>> getEmployees({bool hanyaAktif = true});
  Future<void> saveEmployee(Employee employee);
  Future<void> deleteEmployee(String id);

  // ---- Absen ----
  Future<void> catatAbsen(AttendanceRecord record);

  /// Hapus 1 catatan absen (koreksi oleh admin). Di Firebase hanya admin yang
  /// diizinkan server; karyawan (anonim) akan ditolak.
  Future<void> hapusAbsen(String id);

  /// Semua catatan pada 1 tanggal (yyyy-MM-dd), terurut waktu.
  Future<List<AttendanceRecord>> getRecordsByDate(DateTime tanggal);

  /// Status hari ini untuk 1 karyawan.
  Future<TodayStatus> getTodayStatus(String employeeId);
}
