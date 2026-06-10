// Unit test sederhana untuk logika inti (tanpa perlu device).
// Jalankan: flutter test

import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_absen/models/employee.dart';
import 'package:aplikasi_absen/models/attendance_record.dart';
import 'package:aplikasi_absen/data/attendance_repository.dart';

void main() {
  group('Employee.inisial', () {
    test('dua kata -> 2 huruf', () {
      expect(const Employee(id: '1', nama: 'Budi Santoso').inisial, 'BS');
    });
    test('satu kata -> 1 huruf', () {
      expect(const Employee(id: '2', nama: 'Siti').inisial, 'S');
    });
    test('spasi berlebih aman', () {
      expect(const Employee(id: '3', nama: '  Andi  ').inisial, 'A');
    });
  });

  group('AttendanceRecord serialisasi', () {
    test('toMap lalu fromMap menghasilkan data sama', () {
      final r = AttendanceRecord(
        id: 'r1',
        employeeId: 'e1',
        employeeNama: 'Budi',
        type: AttendanceType.masuk,
        waktu: DateTime(2026, 6, 7, 8, 5),
      );
      final r2 = AttendanceRecord.fromMap(r.toMap());
      expect(r2.employeeNama, 'Budi');
      expect(r2.type, AttendanceType.masuk);
      expect(r2.waktu, DateTime(2026, 6, 7, 8, 5));
      expect(r2.tanggalKey, '2026-06-07');
    });
  });

  group('TodayStatus.aksiBerikutnya', () {
    test('belum ada catatan -> Masuk', () {
      expect(const TodayStatus().aksiBerikutnya, AttendanceType.masuk);
    });
    test('terakhir Masuk -> Pulang', () {
      const s = TodayStatus(lastType: AttendanceType.masuk);
      expect(s.aksiBerikutnya, AttendanceType.pulang);
    });
    test('terakhir Pulang -> Masuk (shift berikutnya)', () {
      const s = TodayStatus(lastType: AttendanceType.pulang);
      expect(s.aksiBerikutnya, AttendanceType.masuk);
    });
  });
}
