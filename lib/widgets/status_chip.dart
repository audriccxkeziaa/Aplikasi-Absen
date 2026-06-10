import 'package:flutter/material.dart';

import '../data/attendance_repository.dart';
import '../theme.dart';
import '../utils/format.dart';

/// Label kecil yang merangkum status absen seseorang hari ini.
class StatusChip extends StatelessWidget {
  final TodayStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color warna;
    late final String teks;
    late final IconData ikon;

    if (status.masuk == null) {
      warna = Colors.grey;
      teks = 'Belum absen';
      ikon = Icons.remove_circle_outline;
    } else if (status.pulang != null) {
      warna = AppTheme.pulang;
      teks = 'Pulang ${Fmt.jam(status.pulang!)}';
      ikon = Icons.logout;
    } else {
      final telat = Fmt.terlambat(status.masuk!);
      warna = telat ? AppTheme.terlambat : AppTheme.masuk;
      teks = '${telat ? 'Telat ' : 'Masuk '}${Fmt.jam(status.masuk!)}';
      ikon = telat ? Icons.warning_amber_rounded : Icons.login;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 16, color: warna),
          const SizedBox(width: 4),
          Text(
            teks,
            style: TextStyle(
              color: warna,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
