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

    test('fotoBase64 ikut tersimpan & terbaca', () {
      final r = AttendanceRecord(
        id: 'r1',
        employeeId: 'e1',
        employeeNama: 'Budi',
        type: AttendanceType.masuk,
        waktu: DateTime(2026, 6, 7, 8, 5),
        fotoBase64: 'QUJD', // "ABC"
      );
      final r2 = AttendanceRecord.fromMap(r.toMap());
      expect(r2.adaFoto, isTrue);
      expect(r2.fotoBase64, 'QUJD');
    });
  });

  group('AttendanceRecord.jamHpMencurigakan', () {
    // Simulasikan dokumen Firestore: waktuMs = jam HP, waktuServerMs = jam server.
    AttendanceRecord buat({required DateTime hp, DateTime? server}) {
      final map = {
        'id': 'r',
        'employeeId': 'e',
        'employeeNama': 'A',
        'type': 'masuk',
        'waktuMs': hp.millisecondsSinceEpoch,
        if (server != null) 'waktuServerMs': server.millisecondsSinceEpoch,
      };
      return AttendanceRecord.fromMap(map);
    }

    test('tanpa jam server -> tidak mencurigakan', () {
      final r = buat(hp: DateTime(2026, 6, 7, 8, 0));
      expect(r.jamHpMencurigakan, isFalse);
      expect(r.waktu, DateTime(2026, 6, 7, 8, 0));
    });

    test('jam HP = jam server -> tidak mencurigakan', () {
      final t = DateTime(2026, 6, 7, 8, 0);
      expect(buat(hp: t, server: t).jamHpMencurigakan, isFalse);
    });

    test('jam HP mundur jauh dari server -> mencurigakan, waktu pakai server',
        () {
      final server = DateTime(2026, 6, 7, 8, 30); // server: telat
      final hp = DateTime(2026, 6, 7, 8, 0); // HP diundur biar tak telat
      final r = buat(hp: hp, server: server);
      expect(r.jamHpMencurigakan, isTrue);
      expect(r.waktu, server); // waktu resmi = jam server
      expect(r.waktuHp, hp);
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
