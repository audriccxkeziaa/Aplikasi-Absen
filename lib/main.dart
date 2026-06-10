import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'config.dart';
import 'data/repository_provider.dart';
import 'screens/home_screen.dart';
import 'screens/mode_select_screen.dart';
import 'screens/rekap_screen.dart';
import 'services/device_settings.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Format tanggal/jam Bahasa Indonesia.
  await initializeDateFormatting('id', null);

  // CATATAN FIREBASE: bila AppConfig.useFirebase = true, inisialisasi Firebase
  // dilakukan di dalam Repo.init() / FirebaseRepository (lihat SETUP.md).
  await Repo.init();

  runApp(const AbsenApp());
}

class AbsenApp extends StatelessWidget {
  const AbsenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const RootRouter(),
    );
  }
}

/// Menentukan layar sesuai peran HP (warung / admin), dan menyegarkan
/// saat peran berubah.
class RootRouter extends StatefulWidget {
  const RootRouter({super.key});

  @override
  State<RootRouter> createState() => _RootRouterState();
}

class _RootRouterState extends State<RootRouter> {
  DeviceMode? _mode;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final s = await DeviceSettings.load();
    if (!mounted) return;
    setState(() {
      _mode = s.mode;
      _loading = false;
    });
  }

  /// Kembali ke pemilihan mode (dipakai tombol "Ganti Mode HP").
  Future<void> _gantiMode() async {
    final s = await DeviceSettings.load();
    await s.reset();
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    switch (_mode) {
      case null:
        return ModeSelectScreen(onSelesai: _muat);
      case DeviceMode.warung:
        return HomeScreen(onGantiMode: _gantiMode);
      case DeviceMode.admin:
        return RekapScreen(onGantiMode: _gantiMode);
    }
  }
}
