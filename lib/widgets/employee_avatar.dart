import 'package:flutter/material.dart';

import '../models/employee.dart';

/// Lingkaran berisi inisial nama karyawan.
class EmployeeAvatar extends StatelessWidget {
  final Employee employee;
  final double size;

  const EmployeeAvatar({super.key, required this.employee, this.size = 48});

  @override
  Widget build(BuildContext context) {
    // Warna stabil berdasarkan nama (selalu sama untuk orang yang sama).
    final hue = (employee.nama.hashCode % 360).abs().toDouble();
    final bg = HSLColor.fromAHSL(1, hue, 0.45, 0.55).toColor();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        employee.inisial,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.38,
        ),
      ),
    );
  }
}
