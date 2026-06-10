import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/attendance_record.dart';
import '../models/employee.dart';
import 'attendance_repository.dart';
import 'seed_data.dart';

/// Implementasi penyimpanan LOKAL (di HP ini saja) memakai shared_preferences.
/// Tidak butuh internet. Cocok untuk demo & sebelum Firebase disetup.
class LocalRepository implements AttendanceRepository {
  static const _kEmployees = 'employees_v1';
  static const _kAttendance = 'attendance_v1';
  static const _kSeeded = 'seeded_v1';

  late SharedPreferences _prefs;

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    // Isi data contoh sekali saja di pemakaian pertama.
    if (!(_prefs.getBool(_kSeeded) ?? false)) {
      await _writeEmployees(seedEmployees);
      await _prefs.setBool(_kSeeded, true);
    }
  }

  // ---------------- Karyawan ----------------

  List<Employee> _readEmployees() {
    final raw = _prefs.getString(_kEmployees);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Employee.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _writeEmployees(List<Employee> employees) async {
    final raw = jsonEncode(employees.map((e) => e.toMap()).toList());
    await _prefs.setString(_kEmployees, raw);
  }

  @override
  Future<List<Employee>> getEmployees({bool hanyaAktif = true}) async {
    var list = _readEmployees();
    if (hanyaAktif) list = list.where((e) => e.aktif).toList();
    list.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
    return list;
  }

  @override
  Future<void> saveEmployee(Employee employee) async {
    final list = _readEmployees();
    final idx = list.indexWhere((e) => e.id == employee.id);
    if (idx >= 0) {
      list[idx] = employee;
    } else {
      list.add(employee);
    }
    await _writeEmployees(list);
  }

  @override
  Future<void> deleteEmployee(String id) async {
    final list = _readEmployees()..removeWhere((e) => e.id == id);
    await _writeEmployees(list);
  }

  // ---------------- Absen ----------------

  List<AttendanceRecord> _readRecords() {
    final raw = _prefs.getString(_kAttendance);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AttendanceRecord.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _writeRecords(List<AttendanceRecord> records) async {
    final raw = jsonEncode(records.map((e) => e.toMap()).toList());
    await _prefs.setString(_kAttendance, raw);
  }

  @override
  Future<void> catatAbsen(AttendanceRecord record) async {
    final list = _readRecords()..add(record);
    await _writeRecords(list);
  }

  @override
  Future<void> hapusAbsen(String id) async {
    final list = _readRecords()..removeWhere((r) => r.id == id);
    await _writeRecords(list);
  }

  @override
  Future<List<AttendanceRecord>> getRecordsByDate(DateTime tanggal) async {
    final key = _dateKey(tanggal);
    final list = _readRecords().where((r) => r.tanggalKey == key).toList();
    list.sort((a, b) => a.waktu.compareTo(b.waktu));
    return list;
  }

  @override
  Future<TodayStatus> getTodayStatus(String employeeId) async {
    final key = _dateKey(DateTime.now());
    final today = _readRecords()
        .where((r) => r.employeeId == employeeId && r.tanggalKey == key)
        .toList()
      ..sort((a, b) => a.waktu.compareTo(b.waktu));

    if (today.isEmpty) return const TodayStatus();

    DateTime? masuk;
    DateTime? pulang;
    for (final r in today) {
      if (r.type == AttendanceType.masuk) {
        masuk ??= r.waktu; // masuk pertama
      } else {
        pulang = r.waktu; // pulang terakhir
      }
    }
    return TodayStatus(masuk: masuk, pulang: pulang, lastType: today.last.type);
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
