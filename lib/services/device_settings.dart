import 'package:shared_preferences/shared_preferences.dart';

/// Peran HP ini.
enum DeviceMode {
  /// HP yang ditaruh di warung — hanya untuk absen (pengganti mesin absen).
  warung,

  /// HP pribadi om — untuk memantau rekap & kelola karyawan dari mana saja.
  admin;

  static DeviceMode? fromString(String? v) {
    switch (v) {
      case 'warung':
        return DeviceMode.warung;
      case 'admin':
        return DeviceMode.admin;
      default:
        return null;
    }
  }
}

/// Menyimpan peran HP ini (warung / admin) secara lokal.
class DeviceSettings {
  static const _kMode = 'device_mode';

  final SharedPreferences _prefs;
  DeviceSettings._(this._prefs);

  static Future<DeviceSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return DeviceSettings._(prefs);
  }

  DeviceMode? get mode => DeviceMode.fromString(_prefs.getString(_kMode));

  Future<void> setMode(DeviceMode mode) => _prefs.setString(_kMode, mode.name);

  /// Kembali ke layar pemilihan mode.
  Future<void> reset() => _prefs.remove(_kMode);
}
