// ============================================================================
//  FirebaseRepository — TEMPLATE
//
//  Cara pakai (lihat SETUP.md bagian "Upgrade ke Firebase"):
//    1) Selesaikan setup Firebase + jalankan: flutterfire configure
//       (menghasilkan lib/firebase_options.dart)
//    2) Buka komentar dependency firebase_* di pubspec.yaml, lalu pub get
//    3) SALIN file ini ke:  lib/data/firebase_repository.dart
//    4) Di lib/data/repository_provider.dart, buka komentar baris bertanda
//       // FIREBASE:
//    5) Set AppConfig.useFirebase = true
//
//  Catatan desain: semua query memakai 1 filter sederhana lalu disaring/urut
//  di sisi aplikasi. Tujuannya supaya TIDAK perlu membuat composite index di
//  Firestore (lebih mudah untuk pemula). Data 10 orang sangat kecil, jadi aman.
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/attendance_record.dart';
import '../models/employee.dart';
import 'attendance_repository.dart';

class FirebaseRepository implements AttendanceRepository {
  late final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _employees =>
      _db.collection('employees');
  CollectionReference<Map<String, dynamic>> get _attendance =>
      _db.collection('attendance');

  @override
  Future<void> init() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    _db = FirebaseFirestore.instance;

    // Login anonim sebagai default (cukup untuk HP warung membaca karyawan &
    // mencatat absen). HP Admin nanti akan login email/password (AuthService).
    // Bila admin sudah login (sesi tersimpan), currentUser != null -> dibiarkan.
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    // Catatan: TIDAK ada auto-seed karyawan di sini. Aturan server hanya
    // mengizinkan admin menulis koleksi employees, jadi karyawan ditambahkan
    // oleh om dari HP Admin (menu Kelola Karyawan).
  }

  // ---------------- Karyawan ----------------

  @override
  Future<List<Employee>> getEmployees({bool hanyaAktif = true}) async {
    final snap = await _employees.get();
    var list = snap.docs.map((d) => Employee.fromMap(d.data())).toList();
    if (hanyaAktif) list = list.where((e) => e.aktif).toList();
    list.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
    return list;
  }

  @override
  Future<void> saveEmployee(Employee employee) =>
      _employees.doc(employee.id).set(employee.toMap());

  @override
  Future<void> deleteEmployee(String id) => _employees.doc(id).delete();

  // ---------------- Absen ----------------

  @override
  Future<void> catatAbsen(AttendanceRecord record) {
    // Tambahkan jam SERVER sebagai waktu resmi. Tak bisa diakali dengan
    // mengubah jam HP — server Firebase yang mengisi nilainya saat tersimpan.
    final map = record.toMap()..['waktuServer'] = FieldValue.serverTimestamp();
    return _attendance.doc(record.id).set(map);
  }

  @override
  Future<void> hapusAbsen(String id) => _attendance.doc(id).delete();

  /// Salin jam server (Timestamp) ke 'waktuServerMs' (int) agar model bisa
  /// membacanya tanpa bergantung pada tipe khusus Firestore.
  AttendanceRecord _recordDari(Map<String, dynamic> data) {
    final ts = data['waktuServer'];
    if (ts is Timestamp) {
      data = {...data, 'waktuServerMs': ts.millisecondsSinceEpoch};
    }
    return AttendanceRecord.fromMap(data);
  }

  @override
  Future<List<AttendanceRecord>> getRecordsByDate(DateTime tanggal) async {
    final key = _dateKey(tanggal);
    final snap =
        await _attendance.where('tanggalKey', isEqualTo: key).get();
    final list = snap.docs.map((d) => _recordDari(d.data())).toList();
    list.sort((a, b) => a.waktu.compareTo(b.waktu));
    return list;
  }

  @override
  Future<TodayStatus> getTodayStatus(String employeeId) async {
    final key = _dateKey(DateTime.now());
    final snap =
        await _attendance.where('tanggalKey', isEqualTo: key).get();
    final today = snap.docs
        .map((d) => _recordDari(d.data()))
        .where((r) => r.employeeId == employeeId)
        .toList()
      ..sort((a, b) => a.waktu.compareTo(b.waktu));

    if (today.isEmpty) return const TodayStatus();
    DateTime? masuk;
    DateTime? pulang;
    for (final r in today) {
      if (r.type == AttendanceType.masuk) {
        masuk ??= r.waktu;
      } else {
        pulang = r.waktu;
      }
    }
    return TodayStatus(masuk: masuk, pulang: pulang, lastType: today.last.type);
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
