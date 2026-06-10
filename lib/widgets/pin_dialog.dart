import 'package:flutter/material.dart';

import '../config.dart';

/// Menampilkan dialog PIN admin.
/// Mengembalikan `true` bila PIN benar (atau bila PIN dimatikan di config),
/// `false` bila dibatalkan.
Future<bool> mintaPin(
  BuildContext context, {
  String judul = 'PIN Admin',
  String pesan = 'Masukkan PIN untuk melanjutkan.',
}) async {
  if (AppConfig.adminPin.isEmpty) return true;

  final controller = TextEditingController();
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      String? error;
      return StatefulBuilder(
        builder: (ctx, setSt) {
          void cek() {
            if (controller.text == AppConfig.adminPin) {
              Navigator.pop(ctx, true);
            } else {
              setSt(() => error = 'PIN salah');
            }
          }

          return AlertDialog(
            title: Text(judul),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(pesan),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, letterSpacing: 8),
                  decoration: InputDecoration(
                    hintText: '••••',
                    errorText: error,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => cek(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(onPressed: cek, child: const Text('Lanjut')),
            ],
          );
        },
      );
    },
  );
  return hasil ?? false;
}
