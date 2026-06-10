import 'package:flutter/material.dart';

import '../config.dart';
import '../services/auth_service.dart';
import '../theme.dart';

/// Layar login admin (mode Firebase). Pop dengan `true` bila login berhasil.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController(text: AppConfig.adminEmail);
  final _password = TextEditingController();
  bool _loading = false;
  bool _lihatSandi = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_password.text.isEmpty) {
      setState(() => _error = 'Masukkan password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await AuthService.instance.loginAdmin(
      _email.text,
      _password.text,
    );
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _loading = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Admin')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 12),
            const Icon(Icons.admin_panel_settings,
                size: 64, color: AppTheme.primary),
            const SizedBox(height: 12),
            const Text(
              'Masuk sebagai admin (om) untuk memantau rekap & kelola karyawan. '
              'Hanya akun admin yang bisa.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              enabled: !_loading,
              decoration: const InputDecoration(
                labelText: 'Email admin',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _password,
              obscureText: !_lihatSandi,
              enabled: !_loading,
              onSubmitted: (_) => _masuk(),
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock_outline),
                errorText: _error,
                suffixIcon: IconButton(
                  icon: Icon(
                    _lihatSandi ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _lihatSandi = !_lihatSandi),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _masuk,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login),
              label: Text(_loading ? 'Memeriksa…' : 'Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
